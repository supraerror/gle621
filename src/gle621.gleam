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
import gleam/http
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/int
import gleam/json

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
) -> Result(List(E6Post), json.DecodeError) {
  json.parse(response.body, post.e6_posts_response_decoder())
}

/// Decodes the response to `post_request`.
pub fn decode_post(
  response: Response(String),
) -> Result(E6Post, json.DecodeError) {
  json.parse(response.body, post.e6_post_decoder())
}
