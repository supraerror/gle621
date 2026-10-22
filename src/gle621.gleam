import dream_http_client/client
import e6client.{type E6Client}
import e6post.{type E6Post}
import gleam/http
import gleam/int
import gleam/io
import gleam/json
import gleam/result
import gleam/uri

pub fn get_posts(
  cl: E6Client,
  tags: String,
  limits: Int,
) -> Result(List(E6Post), client.SendError) {
  let query: List(#(String, String)) = [
    #("tags", tags),
    #("limit", limits |> int.to_string),
  ]

  cl.inner
  |> client.method(http.Get)
  |> client.path("/posts.json")
  |> client.query(query |> uri.query_to_string())
  |> client.send()
  |> result.try(fn(response: client.HttpResponse) -> Result(
    List(E6Post),
    client.SendError,
  ) {
    case response.body |> json.parse(e6post.e6_posts_response_decoder()) {
      Ok(a) -> Ok(a)
      Error(_) -> Error(client.RequestError(""))
    }
  })
}

pub fn get_post(cl: E6Client, id: Int) -> Result(E6Post, client.SendError) {
  let path = "/posts/" <> id |> int.to_string <> ".json"

  cl.inner
  |> client.method(http.Get)
  |> client.path(path)
  |> client.send()
  |> result.try(fn(response: client.HttpResponse) -> Result(
    E6Post,
    client.SendError,
  ) {
    case response.body |> json.parse(e6post.e6_post_decoder()) {
      Ok(a) -> Ok(a)
      Error(_) -> Error(client.RequestError(""))
    }
  })
}

pub fn main() -> Nil {
  io.println("Hello from gle621!")
}
