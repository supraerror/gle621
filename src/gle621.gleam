//// Build requests to the e621 / e926 API and decode their responses.
////
//// gle621 never sends anything itself, so it runs on both the Erlang and the
//// JavaScript targets: send the requests with the HTTP client of your target
//// (`gleam_httpc` on Erlang, `gleam_fetch` on JavaScript), then give the
//// response back to a `decode_*` function.
////
//// All requests use the v2 format of the API (`?v2=true`).
////
//// ```gleam
//// import gle621/client
//// import gle621
//// import gleam/httpc
////
//// let e6 = client.new_safe("my_username", "my_api_key")
//// let assert Ok(response) =
////   httpc.send(gle621.posts_request(e6, "kirby rating:s", 10))
//// let assert Ok(posts) = gle621.decode_posts(response)
//// ```

import gle621/client.{type E6Client}
import gle621/post.{type E6Post}
import gleam/dynamic/decode.{type Decoder}
import gleam/http
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/int
import gleam/json
import gleam/list
import gleam/result
import gleam/string

/// Why a response could not be turned into posts.
pub type E6Error {
  /// The server answered with a status other than 200
  /// (bad credentials, rate limit, unknown post…).
  UnexpectedStatus(status: Int, body: String)
  /// The body is not the expected JSON; the message says which field failed.
  InvalidBody(message: String)
}

const v2 = #("v2", "true")

/// Request for one page of posts matching `tags`, newest first.
///
/// `tags` uses the e621 search syntax, e.g. `"kirby rating:s order:score"`.
/// `limit` is the number of posts to return, capped at 320 by the API.
/// Decode the response with `decode_posts`.
pub fn posts_request(
  cl: E6Client,
  tags: String,
  limit: Int,
) -> Request(String) {
  cl.inner
  |> request.set_method(http.Get)
  |> request.set_path("/posts.json")
  |> request.set_query([
    #("tags", tags),
    #("limit", int.to_string(int.min(limit, 320))),
    v2,
  ])
}

/// Request for a single post by its id. Decode the response with `decode_post`.
pub fn post_request(cl: E6Client, id: Int) -> Request(String) {
  cl.inner
  |> request.set_method(http.Get)
  |> request.set_path("/posts/" <> int.to_string(id) <> ".json")
  |> request.set_query([v2])
}

/// Decodes the response to `posts_request`.
pub fn decode_posts(
  response: Response(String),
) -> Result(List(E6Post), E6Error) {
  decode_response(response, post.e6_posts_response_decoder())
}

/// Decodes the response to `post_request`.
/// An unknown id gives `UnexpectedStatus(404, _)`.
pub fn decode_post(response: Response(String)) -> Result(E6Post, E6Error) {
  decode_response(response, post.e6_post_decoder())
}

/// Checks for a 200 status and decodes the body.
fn decode_response(
  response: Response(String),
  decoder: Decoder(a),
) -> Result(a, E6Error) {
  case response.status {
    200 ->
      response.body
      |> json.parse(decoder)
      |> result.map_error(fn(err_json) {
        case err_json {
          json.UnexpectedEndOfInput -> "UnexpectedEndOfInput"
          json.UnexpectedByte(s) -> "UnexpectedByte : " <> s
          json.UnexpectedSequence(s) -> "UnexpectedSequence : " <> s
          json.UnableToDecode(li) ->
            li
            |> list.map(decode_error_to_string)
            |> string.join(" ")
        }
        |> InvalidBody
      })
    status -> Error(UnexpectedStatus(status:, body: response.body))
  }
}

fn decode_error_to_string(error: decode.DecodeError) -> String {
  "expected: "
  <> error.expected
  <> " found: "
  <> error.found
  <> " path: "
  <> error.path |> string.join(".")
}
