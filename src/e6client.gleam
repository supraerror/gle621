import dream_http_client/client
import gleam/bit_array
import gleam/http

pub type E6Client {
  E6Client(inner: client.ClientRequest)
}

pub fn new(username: String, api_key: String) -> E6Client {
  let user_agent = "Gle621/1.0 (by " <> username <> " on e621)"

  let auth = username <> ":" <> api_key
  let auth_header =
    "Basic "
    <> auth
    |> bit_array.from_string
    |> bit_array.base64_encode(True)

  client.new()
  |> client.host("e621.net")
  |> client.scheme(http.Https)
  |> client.add_header("User-Agent", user_agent)
  |> client.add_header("Authorization", auth_header)
  |> E6Client
}

pub fn new_safe(username: String, api_key: String) -> E6Client {
  let user_agent = "Gle621/1.0 (by " <> username <> " on e621)"

  let auth = username <> ":" <> api_key
  let auth_header =
    "Basic "
    <> auth
    |> bit_array.from_string
    |> bit_array.base64_encode(True)

  client.new()
  |> client.host("e926.net")
  |> client.scheme(http.Https)
  |> client.add_header("User-Agent", user_agent)
  |> client.add_header("Authorization", auth_header)
  |> E6Client
}
