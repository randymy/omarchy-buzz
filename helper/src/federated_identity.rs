//! NIP-FA sign-in for Buzz hosted communities.
//!
//! The browser owns the upstream login. The helper receives only the
//! short-lived adapter session through a loopback code exchange, stores that
//! session in the OS secret store, and asks the adapter for a fresh NIP-FI
//! assertion when a relay connection is opened. Assertions are never placed
//! in URLs, IPC frames, logs, or Nostr events.

use base64::Engine;
use nostr::{
    hashes::{sha256, Hash},
    nips::nip98::{HttpData, HttpMethod},
    EventBuilder, JsonUtil, Keys, Tag,
};
use reqwest::{
    header::{HeaderValue, ACCEPT, CONTENT_TYPE},
    redirect::Policy,
    Client, StatusCode,
};
use serde::{Deserialize, Serialize};
use std::time::Duration;
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
    time::timeout,
};
use uuid::Uuid;

const KEYRING_SERVICE: &str = "omarchy-buzz.federated-identity.v1";
const AGENT_KEYRING_SERVICE: &str = "omarchy-buzz.federated-agent.v1";
const ADAPTER_BASE: &str = "https://app.builderlab.xyz/api/goose";
const CALLBACK_PATH: &str = "/omarchy-buzz/callback";
const BUILDERLAB_ORIGIN: &str = "https://app.builderlab.xyz";
const RESPONSE_BYTES: usize = 64 * 1024;
const LOGIN_TIMEOUT: Duration = Duration::from_secs(300);

#[derive(Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Session {
    session_token: String,
    expires_at: String,
}

#[derive(Deserialize)]
struct ExchangeResponse {
    #[serde(alias = "session_credential")]
    session_token: String,
    expires_at: String,
}

#[derive(Deserialize)]
struct SessionResponse {
    expires_at: String,
}

#[derive(Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct AgentGrant {
    access_token: String,
    owner_pubkey: String,
    issuer: String,
    expires_at: u64,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct AgentGrantResponse {
    access_token: String,
    issued_token_type: String,
    token_type: String,
    expires_in: u64,
    nostr_owner_pubkey: String,
    nip_fi_issuer: String,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct AssertionResponse {
    assertion: String,
    nostr_pubkey: String,
    expires_at: u64,
}

#[derive(Deserialize)]
struct ErrorResponse {
    error: Option<String>,
}

fn same_expiry(left: &str, right: &str) -> bool {
    let parse = |value: &str| chrono::DateTime::parse_from_rfc3339(value).ok();
    match (parse(left), parse(right)) {
        (Some(left), Some(right)) => {
            left.timestamp() == right.timestamp()
                && left.timestamp_subsec_nanos() == right.timestamp_subsec_nanos()
        }
        _ => false,
    }
}

/// The public Buzz hosted-community deployment uses the Builderlab adapter.
pub(crate) fn supported(relay: &str) -> bool {
    url::Url::parse(relay)
        .ok()
        .and_then(|u| (u.scheme() == "wss").then(|| u.host_str().map(str::to_owned)))
        .flatten()
        .is_some_and(|host| {
            host == "communities.buzz.xyz" || host.ends_with(".communities.buzz.xyz")
        })
}

fn relay_url(relay: &str) -> Result<String, &'static str> {
    let u = url::Url::parse(relay).map_err(|_| "invalid_relay")?;
    let host = u.host_str().ok_or("invalid_relay")?;
    let authority = match u.port() {
        Some(port) => format!("{host}:{port}"),
        None => host.to_owned(),
    };
    Ok(format!("wss://{authority}"))
}

fn account(relay: &str, keys: &Keys) -> String {
    format!("{}|{}", relay, keys.public_key().to_hex())
}

fn entry(relay: &str, keys: &Keys) -> Result<keyring::Entry, &'static str> {
    keyring::Entry::new(KEYRING_SERVICE, &account(relay, keys)).map_err(|_| "identity_unavailable")
}

fn load_session(relay: &str, keys: &Keys) -> Result<Option<Session>, &'static str> {
    let entry = entry(relay, keys)?;
    match entry.get_password() {
        Ok(raw) => serde_json::from_str(&raw)
            .map(Some)
            .map_err(|_| "identity_invalid"),
        Err(keyring::Error::NoEntry) => Ok(None),
        Err(_) => Err("identity_unavailable"),
    }
}

fn save_session(relay: &str, keys: &Keys, session: &Session) -> Result<(), &'static str> {
    let raw = serde_json::to_string(session).map_err(|_| "identity_unavailable")?;
    entry(relay, keys)?
        .set_password(&raw)
        .map_err(|_| "identity_unavailable")
}

fn clear_session(relay: &str, keys: &Keys) -> Result<(), &'static str> {
    let entry = entry(relay, keys)?;
    match entry.delete_credential() {
        Ok(()) | Err(keyring::Error::NoEntry) => Ok(()),
        Err(_) => Err("identity_unavailable"),
    }
}

fn agent_entry(relay: &str, keys: &Keys) -> Result<keyring::Entry, &'static str> {
    keyring::Entry::new(
        AGENT_KEYRING_SERVICE,
        &format!("{}|{}", relay, keys.public_key().to_hex()),
    )
    .map_err(|_| "identity_unavailable")
}

fn load_grant(relay: &str, keys: &Keys) -> Result<Option<AgentGrant>, &'static str> {
    let entry = agent_entry(relay, keys)?;
    match entry.get_password() {
        Ok(raw) => serde_json::from_str(&raw)
            .map(Some)
            .map_err(|_| "identity_invalid"),
        Err(keyring::Error::NoEntry) => Ok(None),
        Err(_) => Err("identity_unavailable"),
    }
}

fn save_grant(relay: &str, keys: &Keys, grant: &AgentGrant) -> Result<(), &'static str> {
    let raw = serde_json::to_string(grant).map_err(|_| "identity_unavailable")?;
    agent_entry(relay, keys)?
        .set_password(&raw)
        .map_err(|_| "identity_unavailable")
}

fn clear_grant(relay: &str, keys: &Keys) -> Result<(), &'static str> {
    match agent_entry(relay, keys)?.delete_credential() {
        Ok(()) | Err(keyring::Error::NoEntry) => Ok(()),
        Err(_) => Err("identity_unavailable"),
    }
}

fn client() -> Result<Client, &'static str> {
    Client::builder()
        .no_proxy()
        .no_gzip()
        .no_brotli()
        .no_deflate()
        .no_zstd()
        .redirect(Policy::none())
        .connect_timeout(Duration::from_secs(10))
        .timeout(Duration::from_secs(30))
        .build()
        .map_err(|_| "federated_identity_unavailable")
}

fn nip98(keys: &Keys, endpoint: &str, body: &[u8]) -> Result<HeaderValue, &'static str> {
    let data = HttpData::new(
        nostr::Url::parse(endpoint).map_err(|_| "federated_identity_unavailable")?,
        HttpMethod::POST,
    )
    .payload(sha256::Hash::hash(body));
    let nonce = Tag::parse(["nonce", &Uuid::new_v4().to_string()])
        .map_err(|_| "federated_identity_unavailable")?;
    let event = EventBuilder::http_auth(data)
        .tags([nonce])
        .sign_with_keys(keys)
        .map_err(|_| "federated_identity_unavailable")?;
    let value = format!(
        "Nostr {}",
        base64::engine::general_purpose::STANDARD.encode(event.as_json().as_bytes())
    );
    let mut header = HeaderValue::from_str(&value).map_err(|_| "federated_identity_unavailable")?;
    header.set_sensitive(true);
    Ok(header)
}

async fn bounded_body(response: reqwest::Response) -> Result<Vec<u8>, &'static str> {
    if response
        .content_length()
        .is_some_and(|n| n > RESPONSE_BYTES as u64)
    {
        return Err("federated_identity_rejected");
    }
    let mut response = response;
    let mut bytes = Vec::new();
    while let Some(chunk) = response
        .chunk()
        .await
        .map_err(|_| "federated_identity_unavailable")?
    {
        if bytes.len().saturating_add(chunk.len()) > RESPONSE_BYTES {
            return Err("federated_identity_rejected");
        }
        bytes.extend_from_slice(&chunk);
    }
    Ok(bytes)
}

fn exchange_error_class(body: &[u8]) -> &'static str {
    let text = String::from_utf8_lossy(body).to_ascii_lowercase();
    if text.trim() == "unknown login exchange code" {
        "unknown_code"
    } else if text.trim_start().starts_with('{') {
        "json_error"
    } else if text.trim().is_empty() {
        "empty_body"
    } else {
        "text_error"
    }
}

fn code_from_callback(
    request: &str,
    expected_path: &str,
) -> Result<(String, Option<String>), &'static str> {
    let line = request
        .lines()
        .next()
        .ok_or("federated_identity_rejected")?;
    let target = line
        .strip_prefix("GET ")
        .and_then(|rest| rest.split_once(" HTTP/1."))
        .map(|(path, _)| path)
        .ok_or("federated_identity_rejected")?;
    let url = url::Url::parse(&format!("http://127.0.0.1{target}"))
        .map_err(|_| "federated_identity_rejected")?;
    if url.path() != expected_path {
        return Err("federated_identity_rejected");
    }
    let code = url
        .query_pairs()
        .find(|(key, _)| key == "code")
        .map(|(_, value)| value.into_owned());
    let error = url
        .query_pairs()
        .find(|(key, _)| key == "error")
        .map(|(_, value)| value.into_owned());
    match (code, error) {
        (Some(code), _) if !code.is_empty() => Ok((code, None)),
        (_, Some(error)) if !error.is_empty() => Ok((String::new(), Some(error))),
        _ => Err("federated_identity_rejected"),
    }
}

struct CallbackRequest {
    stream: tokio::net::TcpStream,
    code: String,
}

async fn callback(
    listener: TcpListener,
    expected_path: &str,
) -> Result<CallbackRequest, &'static str> {
    let (mut stream, _) = timeout(LOGIN_TIMEOUT, listener.accept())
        .await
        .map_err(|_| "federated_identity_unavailable")?
        .map_err(|_| "federated_identity_unavailable")?;
    let mut bytes = Vec::with_capacity(4096);
    let mut chunk = [0u8; 1024];
    while bytes.len() < 16 * 1024 {
        let count = timeout(Duration::from_secs(10), stream.read(&mut chunk))
            .await
            .map_err(|_| "federated_identity_unavailable")?
            .map_err(|_| "federated_identity_unavailable")?;
        if count == 0 {
            break;
        }
        bytes.extend_from_slice(&chunk[..count]);
        if bytes.windows(4).any(|window| window == b"\r\n\r\n") {
            break;
        }
    }
    let result = std::str::from_utf8(&bytes)
        .ok()
        .and_then(|request| code_from_callback(request, expected_path).ok())
        .ok_or("federated_identity_rejected")?;
    if result.1.is_some() {
        callback_response(stream, false).await;
        return Err("federated_identity_rejected");
    }
    Ok(CallbackRequest {
        stream,
        code: result.0,
    })
}

async fn callback_response(mut stream: tokio::net::TcpStream, success: bool) {
    let body = if success {
        "Buzz sign-in completed. You can close this tab."
    } else {
        "Buzz sign-in could not be completed. Return to Buzz and try again."
    };
    let response = format!(
        "HTTP/1.1 200 OK\r\nContent-Type: text/plain; charset=utf-8\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{}",
        body.len(), body
    );
    let _ = stream.write_all(response.as_bytes()).await;
}

async fn exchange(code: &str, endpoint: &str) -> Result<Session, &'static str> {
    let body = serde_json::json!({ "code": code });
    let body = serde_json::to_vec(&body).map_err(|_| "federated_identity_unavailable")?;
    let response = client()?
        .post(endpoint)
        .header(CONTENT_TYPE, "application/json")
        .header(ACCEPT, "application/json")
        .header("Origin", BUILDERLAB_ORIGIN)
        .body(body)
        .send()
        .await
        .map_err(|_| "federated_identity_unavailable")?;
    if response.status() != StatusCode::OK {
        let status = response.status();
        let body = match bounded_body(response).await {
            Ok(body) => body,
            Err(error) => {
                eprintln!(
                    "omarchy-buzz: hosted sign-in stage=exchange status={} body_error={error}",
                    status
                );
                return Err(error);
            }
        };
        eprintln!(
            "omarchy-buzz: hosted sign-in stage=exchange status={} error_class={}",
            status,
            exchange_error_class(&body)
        );
        return Err(if status == StatusCode::UNAUTHORIZED {
            "federated_identity_rejected"
        } else {
            "federated_identity_unavailable"
        });
    }
    eprintln!("omarchy-buzz: hosted sign-in stage=exchange status=200");
    let body = bounded_body(response).await?;
    let response: ExchangeResponse =
        serde_json::from_slice(&body).map_err(|_| "federated_identity_rejected")?;
    if response.session_token.trim().is_empty() || response.expires_at.trim().is_empty() {
        return Err("federated_identity_rejected");
    }
    Ok(Session {
        session_token: response.session_token,
        expires_at: response.expires_at,
    })
}

fn form_body(agent: &Keys, auth_tag: &str, session: &str) -> Vec<u8> {
    url::form_urlencoded::Serializer::new(String::new())
        .append_pair(
            "grant_type",
            "urn:ietf:params:oauth:grant-type:token-exchange",
        )
        .append_pair("subject_token", session)
        .append_pair(
            "subject_token_type",
            "urn:nostr:params:oauth:token-type:nip-fa-session",
        )
        .append_pair(
            "requested_token_type",
            "urn:nostr:params:oauth:token-type:nip-fi-agent-grant",
        )
        .append_pair("agent_pubkey", &agent.public_key().to_hex())
        .append_pair("owner_attestation", auth_tag)
        .finish()
        .into_bytes()
}

async fn obtain_agent_grant(
    relay: &str,
    owner: &Keys,
    agent: &Keys,
    auth_tag: &str,
) -> Result<AgentGrant, &'static str> {
    let session = load_session(relay, owner)?.ok_or("federated_identity_rejected")?;
    let endpoint = format!("{ADAPTER_BASE}/v1/nip-fi/agent-grant");
    let body = form_body(agent, auth_tag, &session.session_token);
    let proof = nip98(agent, &endpoint, &body)?;
    let response = client()?
        .post(&endpoint)
        .header("Nostr-Authorization", proof)
        .header("Origin", BUILDERLAB_ORIGIN)
        .header(CONTENT_TYPE, "application/x-www-form-urlencoded")
        .header(ACCEPT, "application/json")
        .body(body)
        .send()
        .await
        .map_err(|_| "federated_identity_unavailable")?;
    if response.status() != StatusCode::OK {
        return Err(match response.status() {
            StatusCode::UNAUTHORIZED | StatusCode::FORBIDDEN | StatusCode::BAD_REQUEST => {
                "federated_identity_rejected"
            }
            _ => "federated_identity_unavailable",
        });
    }
    let body = bounded_body(response).await?;
    let response: AgentGrantResponse =
        serde_json::from_slice(&body).map_err(|_| "federated_identity_rejected")?;
    if response.access_token.trim().is_empty()
        || response.issued_token_type != "urn:nostr:params:oauth:token-type:nip-fi-agent-grant"
        || response.token_type != "N_A"
        || response.expires_in == 0
        || response.nostr_owner_pubkey != owner.public_key().to_hex()
        || response.nip_fi_issuer.trim().is_empty()
    {
        return Err("federated_identity_rejected");
    }
    let grant = AgentGrant {
        access_token: response.access_token,
        owner_pubkey: response.nostr_owner_pubkey,
        issuer: response.nip_fi_issuer,
        expires_at: crate::config::now().saturating_add(response.expires_in),
    };
    save_grant(relay, agent, &grant)?;
    Ok(grant)
}

async fn agent_assertion_with_grant(
    relay: &str,
    agent: &Keys,
    grant: &AgentGrant,
) -> Result<String, &'static str> {
    let endpoint = format!("{ADAPTER_BASE}/v1/nip-fi/agent-assertion");
    let body = serde_json::to_vec(&serde_json::json!({
        "relay_url": relay_url(relay)?,
        "nostr_pubkey": agent.public_key().to_hex(),
    }))
    .map_err(|_| "federated_identity_unavailable")?;
    let proof = nip98(agent, &endpoint, &body)?;
    let response = client()?
        .post(&endpoint)
        .bearer_auth(&grant.access_token)
        .header("Nostr-Authorization", proof)
        .header("Origin", BUILDERLAB_ORIGIN)
        .header(CONTENT_TYPE, "application/json")
        .header(ACCEPT, "application/json")
        .body(body)
        .send()
        .await
        .map_err(|_| "federated_identity_unavailable")?;
    if response.status() != StatusCode::OK {
        return Err(match response.status() {
            StatusCode::UNAUTHORIZED | StatusCode::FORBIDDEN | StatusCode::BAD_REQUEST => {
                "federated_identity_rejected"
            }
            _ => "federated_identity_unavailable",
        });
    }
    let body = bounded_body(response).await?;
    let response: AssertionResponse =
        serde_json::from_slice(&body).map_err(|_| "federated_identity_rejected")?;
    if response.nostr_pubkey != agent.public_key().to_hex()
        || response.assertion.split('.').count() != 3
        || response.expires_at <= crate::config::now().saturating_add(5)
    {
        return Err("federated_identity_rejected");
    }
    Ok(response.assertion)
}

/// Returns a fresh assertion for an enrolled agent key. The owner session is
/// used only to obtain/refresh the adapter's agent grant; the relay assertion
/// itself is always bound to the agent key.
pub(crate) async fn agent_assertion(
    relay: &str,
    owner: &Keys,
    agent: &Keys,
    auth_tag: &str,
) -> Result<String, &'static str> {
    if !supported(relay) {
        return Err("federated_identity_unsupported");
    }
    let grant = match load_grant(relay, agent)? {
        Some(grant)
            if grant.owner_pubkey == owner.public_key().to_hex()
                && grant.expires_at > crate::config::now().saturating_add(5) =>
        {
            grant
        }
        _ => {
            let _ = clear_grant(relay, agent);
            obtain_agent_grant(relay, owner, agent, auth_tag).await?
        }
    };
    match agent_assertion_with_grant(relay, agent, &grant).await {
        Ok(assertion) => Ok(assertion),
        Err("federated_identity_rejected") => {
            let _ = clear_grant(relay, agent);
            Err("federated_identity_rejected")
        }
        Err(error) => Err(error),
    }
}

async fn check_session(session: &Session, endpoint: &str) -> Result<String, &'static str> {
    let response = client()?
        .get(endpoint)
        .header("X-BB-Session-Credential", &session.session_token)
        .header(ACCEPT, "application/json")
        .header("Origin", BUILDERLAB_ORIGIN)
        .send()
        .await
        .map_err(|_| "federated_identity_unavailable")?;
    if response.status() != StatusCode::OK {
        eprintln!(
            "omarchy-buzz: hosted sign-in stage=session status={}",
            response.status()
        );
        return Err(if response.status() == StatusCode::UNAUTHORIZED {
            "federated_identity_rejected"
        } else {
            "federated_identity_unavailable"
        });
    }
    eprintln!("omarchy-buzz: hosted sign-in stage=session status=200");
    let body = bounded_body(response).await?;
    let response: SessionResponse =
        serde_json::from_slice(&body).map_err(|_| "federated_identity_rejected")?;
    Ok(response.expires_at)
}

/// Starts the browser flow and commits the session only after the adapter's
/// session check agrees with the exchange response.
pub(crate) async fn sign_in(relay: &str, keys: &Keys) -> Result<(), &'static str> {
    if !supported(relay) {
        return Err("federated_identity_unsupported");
    }
    let listener = TcpListener::bind("127.0.0.1:0")
        .await
        .map_err(|_| "federated_identity_unavailable")?;
    let port = listener
        .local_addr()
        .map_err(|_| "federated_identity_unavailable")?
        .port();
    let callback_path = format!("{CALLBACK_PATH}/{}", Uuid::new_v4().simple());
    let callback_url = format!("http://127.0.0.1:{port}{callback_path}");
    let mut login = url::Url::parse(&format!("{ADAPTER_BASE}/v1/auth/login"))
        .map_err(|_| "federated_identity_unavailable")?;
    login
        .query_pairs_mut()
        .append_pair("type", "cli")
        .append_pair("product", "buzz")
        .append_pair("returnTo", &callback_url);
    crate::links::open_browser(login.as_str())?;
    let callback = callback(listener, &callback_path).await?;
    eprintln!("omarchy-buzz: hosted sign-in stage=callback accepted");
    let session = match exchange(
        &callback.code,
        &format!("{ADAPTER_BASE}/v1/auth/login/exchange"),
    )
    .await
    {
        Ok(session) => session,
        Err(error) => {
            eprintln!("omarchy-buzz: hosted sign-in stage=exchange result={error}");
            callback_response(callback.stream, false).await;
            return Err(error);
        }
    };
    let expires_at = match check_session(&session, &format!("{ADAPTER_BASE}/v1/auth/me")).await {
        Ok(expires_at) => expires_at,
        Err(error) => {
            eprintln!("omarchy-buzz: hosted sign-in stage=session result={error}");
            callback_response(callback.stream, false).await;
            return Err(error);
        }
    };
    if !same_expiry(&expires_at, &session.expires_at) {
        eprintln!("omarchy-buzz: hosted sign-in stage=expiry result=mismatch");
        callback_response(callback.stream, false).await;
        return Err("federated_identity_rejected");
    }
    match save_session(relay, keys, &session) {
        Ok(()) => {
            eprintln!("omarchy-buzz: hosted sign-in stage=keyring result=ok");
            callback_response(callback.stream, true).await;
            Ok(())
        }
        Err(error) => {
            eprintln!("omarchy-buzz: hosted sign-in stage=keyring result={error}");
            callback_response(callback.stream, false).await;
            Err(error)
        }
    }
}

/// Returns a fresh assertion for a hosted relay when a browser session exists.
/// `None` deliberately means “try the ordinary relay path”; the relay's 401
/// then produces the user-facing hosted-sign-in state.
pub(crate) async fn assertion(relay: &str, keys: &Keys) -> Result<Option<String>, &'static str> {
    if !supported(relay) {
        return Ok(None);
    }
    let Some(session) = load_session(relay, keys)? else {
        return Ok(None);
    };
    let endpoint = format!("{ADAPTER_BASE}/v1/identity/assertions");
    let relay_url = relay_url(relay)?;
    let body = serde_json::to_vec(&serde_json::json!({
        "relay_url": relay_url,
        "nostr_pubkey": keys.public_key().to_hex(),
    }))
    .map_err(|_| "federated_identity_unavailable")?;
    let proof = nip98(keys, &endpoint, &body)?;
    let response = client()?
        .post(&endpoint)
        .bearer_auth(&session.session_token)
        .header("Nostr-Authorization", proof)
        .header("Origin", BUILDERLAB_ORIGIN)
        .header(CONTENT_TYPE, "application/json")
        .header(ACCEPT, "application/json")
        .body(body)
        .send()
        .await
        .map_err(|_| "federated_identity_unavailable")?;
    if response.status() == StatusCode::UNAUTHORIZED {
        clear_session(relay, keys)?;
        return Ok(None);
    }
    if response.status() != StatusCode::OK {
        // Parse only to distinguish a definitive refusal from a transient
        // adapter outage; never include the adapter's response in a status.
        let body = bounded_body(response).await.unwrap_or_default();
        let denied = serde_json::from_slice::<ErrorResponse>(&body)
            .ok()
            .and_then(|e| e.error)
            .is_some_and(|e| {
                matches!(
                    e.as_str(),
                    "authorization_denied"
                        | "invalid_proof"
                        | "binding_mismatch"
                        | "fresh_authentication_required"
                )
            });
        return Err(if denied {
            "federated_identity_rejected"
        } else {
            "federated_identity_unavailable"
        });
    }
    let body = bounded_body(response).await?;
    let response: AssertionResponse =
        serde_json::from_slice(&body).map_err(|_| "federated_identity_rejected")?;
    if response.nostr_pubkey != keys.public_key().to_hex()
        || response.assertion.split('.').count() != 3
        || response.expires_at <= crate::config::now().saturating_add(5)
    {
        return Err("federated_identity_rejected");
    }
    Ok(Some(response.assertion))
}

/// Header form used on protected relay HTTP requests. NIP-FI requires this
/// assertion alongside the request's NIP-98 `Authorization` proof.
pub(crate) async fn header(
    relay: &str,
    keys: &Keys,
) -> Result<Option<reqwest::header::HeaderValue>, &'static str> {
    let Some(assertion) = assertion(relay, keys).await? else {
        return Ok(None);
    };
    let mut value = reqwest::header::HeaderValue::from_str(&format!("Bearer {assertion}"))
        .map_err(|_| "federated_identity_rejected")?;
    value.set_sensitive(true);
    Ok(Some(value))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn hosted_relay_matching_is_exact() {
        assert!(supported("wss://omarchy-plugin.communities.buzz.xyz/"));
        assert!(supported("wss://communities.buzz.xyz/"));
        assert!(!supported("wss://communities.buzz.xyz.evil.example/"));
        assert!(!supported("wss://buzz.vperps.com/"));
    }

    #[test]
    fn callback_accepts_only_the_loopback_path_and_code() {
        assert_eq!(
            code_from_callback(
                "GET /omarchy-buzz/callback/nonce?code=abc HTTP/1.1\r\n\r\n",
                "/omarchy-buzz/callback/nonce",
            )
            .unwrap()
            .0,
            "abc"
        );
        assert!(code_from_callback(
            "GET /other?code=abc HTTP/1.1\r\n\r\n",
            "/omarchy-buzz/callback/nonce",
        )
        .is_err());
        assert!(code_from_callback(
            "POST /omarchy-buzz/callback/nonce?code=abc HTTP/1.1\r\n\r\n",
            "/omarchy-buzz/callback/nonce",
        )
        .is_err());
    }

    #[test]
    fn desktop_exchange_response_uses_session_credential() {
        let response: ExchangeResponse = serde_json::from_str(
            r#"{"session_credential":"credential","expires_at":"2030-01-01T00:00:00Z","email":"user@example.com"}"#,
        )
        .unwrap();
        assert_eq!(response.session_token, "credential");
        assert_eq!(response.expires_at, "2030-01-01T00:00:00Z");
    }

    #[test]
    fn desktop_session_response_ignores_account_fields() {
        let response: SessionResponse = serde_json::from_str(
            r#"{"expires_at":"2030-01-01T00:00:00Z","email":"user@example.com","name":"Randy"}"#,
        )
        .unwrap();
        assert_eq!(response.expires_at, "2030-01-01T00:00:00Z");
    }
}
