//// Authenticated client for e621 / e926.
////
//// An `E6Client` does not send anything: it only holds the base request
//// (host, `User-Agent`, `Authorization`) that `gle621` builds requests from.

import gleam/bit_array
import gleam/http
import gleam/http/request.{type Request}

/// A base request with the host, `user-agent` and `authorization` headers
/// already set. Build one with `new` or `new_safe`.
pub type E6Client {
  E6Client(inner: Request(String))
}

/// Client for e621.net (all ratings).
///
/// Get your API key from your e621 account settings ("Manage API Access").
pub fn new(username: String, api_key: String) -> E6Client {
  build("e621.net", username, api_key)
}

/// Client for e926.net, the safe-only mirror of e621 (rating `s` posts only).
pub fn new_safe(username: String, api_key: String) -> E6Client {
  build("e926.net", username, api_key)
}

fn build(host: String, username: String, api_key: String) -> E6Client {
  // Keep the version in sync with gleam.toml
  let user_agent = "Gle621/1.0 (by " <> username <> " on e621)"

  let auth = username <> ":" <> api_key
  let auth_header =
    "Basic "
    <> auth
    |> bit_array.from_string
    |> bit_array.base64_encode(True)

  request.new()
  |> request.set_host(host)
  |> request.set_scheme(http.Https)
  |> request.set_header("user-agent", user_agent)
  |> request.set_header("authorization", auth_header)
  |> E6Client
}
