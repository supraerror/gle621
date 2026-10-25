//// Authenticated client for e621 / e926, or any server running the same API.
////
//// An `E6Client` does not send anything: it only holds the base request
//// (host, `User-Agent`, `Authorization`) that `gle621` builds requests from.

import gleam/bit_array
import gleam/http.{type Scheme}
import gleam/http/request.{type Request}
import gleam/option.{type Option, None, Some}
import gleam/uri

/// A base request with the host, `user-agent` and `authorization` headers
/// already set. Build one with `new`, `new_safe` or `new_custom`.
pub type E6Client {
  E6Client(inner: Request(String))
}

/// Client for e621.net (all ratings).
///
/// Get your API key from your e621 account settings ("Manage API Access").
pub fn new(username: String, api_key: String) -> E6Client {
  build(http.Https, "e621.net", None, "e621", username, api_key)
}

/// Client for e926.net, the safe-only mirror of e621 (rating `s` posts only).
pub fn new_safe(username: String, api_key: String) -> E6Client {
  // e926 shares its accounts with e621
  build(http.Https, "e926.net", None, "e621", username, api_key)
}

/// Client for a self-hosted e621 or any alternative running the same API.
///
/// `base_url` is the root of the site, with an optional port:
/// `"https://booru.example.com"` or `"http://localhost:3000"`.
///
/// Returns `Error(Nil)` when the URL is not `http`/`https`, has no host,
/// or has a path: the API must be served at the root of the domain.
/// The `User-Agent` names this host: `Gle621/1.0 (by <username> on <host>)`.
///
/// ```gleam
/// let assert Ok(e6) =
///   client.new_custom("http://localhost:3000", "my_username", "my_api_key")
/// ```
pub fn new_custom(
  base_url: String,
  username: String,
  api_key: String,
) -> Result(E6Client, Nil) {
  case uri.parse(base_url) {
    Ok(uri.Uri(scheme: Some(scheme), host: Some(host), port:, path:, ..))
      if host != "" && { path == "" || path == "/" }
    ->
      case http.scheme_from_string(scheme) {
        Ok(scheme) -> Ok(build(scheme, host, port, host, username, api_key))
        Error(_) -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn build(
  scheme: Scheme,
  host: String,
  port: Option(Int),
  site: String,
  username: String,
  api_key: String,
) -> E6Client {
  // Keep the version in sync with gleam.toml
  let user_agent = "Gle621/1.0 (by " <> username <> " on " <> site <> ")"

  let auth = username <> ":" <> api_key
  let auth_header =
    "Basic "
    <> auth
    |> bit_array.from_string
    |> bit_array.base64_encode(True)

  let req =
    request.new()
    |> request.set_host(host)
    |> request.set_scheme(scheme)
    |> request.set_header("user-agent", user_agent)
    |> request.set_header("authorization", auth_header)

  case port {
    Some(port) -> request.set_port(req, port)
    None -> req
  }
  |> E6Client
}
