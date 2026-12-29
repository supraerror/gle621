# gle621

A Gleam client for the [e621](https://e621.net) and [e926](https://e926.net) API.

[![Package Version](https://img.shields.io/hexpm/v/gle621)](https://hex.pm/packages/gle621)
[![Hex Docs](https://img.shields.io/badge/hex-docs-ffaff3)](https://hexdocs.pm/gle621/)

This package builds requests and decodes responses, but doesn't send anything
itself. Use it with the HTTP client of your choice, such as `gleam_httpc` on
Erlang or `gleam_fetch` on JavaScript.

```sh
gleam add gle621@1 gleam_httpc
```

```gleam
import gle621
import gle621/client
import gleam/httpc
import gleam/int
import gleam/io
import gleam/list

pub fn main() {
  // Use `client.new_safe` for e926, or `client.new_custom` for another server
  let e6 = client.new("my_username", "my_api_key")

  let request = gle621.posts_request(e6, "kirby rating:s", 10)
  let assert Ok(response) = httpc.send(request)
  let assert Ok(posts) = gle621.decode_posts(response)

  list.each(posts, fn(post) {
    io.println(int.to_string(post.id) <> " by " <> post.uploader_name)
  })
}
```

You can create an API key from your e621 account settings, under "Manage API
Access".

e621 has a hard limit of two requests per second, and asks for no more than one
per second over a sustained period. This package doesn't throttle requests for
you.

On JavaScript, use a server-side runtime such as Node: browsers are expected to
block these requests because of e621's CORS policy.

Further documentation can be found at <https://hexdocs.pm/gle621>.

## Development

```sh
gleam test                      # Run the tests on Erlang
gleam test --target javascript  # Run the tests on JavaScript
```
