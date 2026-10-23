import dream_http_client/client
import e6client.{type E6Client}
import e6post.{type E6Post}
import gleam/dynamic/decode
import gleam/http
import gleam/int
import gleam/io
import gleam/json
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import gleam/uri

fn v2() {
  #("v2", "true")
}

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

pub fn search_posts_paginated(
  cl: E6Client,
  tags: String,
  limit_per_page: Int,
  max_pages: Int,
) -> Result(List(E6Post), client.SendError) {
  do_search_paginated(
    cl,
    tags,
    int.min(limit_per_page, 320),
    max_pages,
    None,
    [],
  )
}

fn do_search_paginated(
  cl: E6Client,
  tags: String,
  limit: Int,
  remaining_pages: Int,
  cursor: Option(String),
  acc: List(E6Post),
) -> Result(List(E6Post), client.SendError) {
  case remaining_pages <= 0 {
    True -> Ok(acc)
    _ -> {
      let query = [#("tags", tags), #("limit", int.to_string(limit)), v2()]

      let query = case cursor {
        Some(c) -> list.append(query, [#("page", c)])
        None -> query
      }

      case
        cl.inner
        |> client.method(http.Get)
        |> client.path("/posts.json")
        |> client.query(query |> uri.query_to_string)
        |> client.send()
        |> result.try(fn(response: client.HttpResponse) -> Result(
          List(E6Post),
          client.SendError,
        ) {
          case response {
            client.HttpResponse(200, _, body:) ->
              case body |> json.parse(e6post.e6_posts_response_decoder()) {
                Ok(a) -> Ok(a)
                Error(err_json) ->
                  case err_json {
                    json.UnexpectedEndOfInput -> "UnexceptedEndOfInput"
                    json.UnexpectedByte(s) -> "UnexpectedByte : " <> s
                    json.UnexpectedSequence(s) -> "UnexceptedSequence : " <> s
                    json.UnableToDecode(li) ->
                      li
                      |> json_decode_list_reader
                      |> string.join(" ")
                  }
                  |> client.RequestError
                  |> Error
              }

            _ -> Error(client.ResponseError(response:))
          }
        })
      {
        Ok([]) -> Ok(acc)
        Ok(posts) -> {
          let new_acc = list.append(acc, posts)

          case list.last(posts) {
            Ok(last_post) -> {
              let next_cursor = "b" <> last_post.id |> int.to_string()
              do_search_paginated(
                cl,
                tags,
                limit,
                remaining_pages - 1,
                Some(next_cursor),
                new_acc,
              )
            }
            Error(_) -> Ok(new_acc)
          }
        }
        Error(e) -> Error(e)
      }
    }
  }
}

fn json_decode_list_reader(li: List(decode.DecodeError)) -> List(String) {
  li |> do_json_decode_list_reader([], _)
}

fn do_json_decode_list_reader(
  acc: List(String),
  li: List(decode.DecodeError),
) -> List(String) {
  case li {
    [] -> acc
    [first, ..] -> {
      let error = case first {
        decode.DecodeError(expected:, found:, path:) ->
          "excepted:"
          <> expected
          <> " found: "
          <> found
          <> " path: "
          <> path |> string.join(".")
      }
      [error, ..acc] |> do_json_decode_list_reader(li)
    }
  }
}

pub fn main() -> Nil {
  let client = e6client.new("username", "api_key")

  case search_posts_paginated(client, "kirby rating:s", 200, 5) {
    Ok(posts) -> {
      io.println(
        "✅ Fetched " <> int.to_string(list.length(posts)) <> " posts in total",
      )
    }
    Error(client.ResponseError(response:)) -> {
      io.println(
        "❌ Error during pagination: "
        <> response.status |> int.to_string
        <> " "
        <> response.body,
      )
    }
    Error(client.RequestError(message:)) -> {
      io.println("RequestError")
      io.println_error("❌ Error during pagination: " <> message)
    }
  }
}
