import gle621
import gle621/client
import gle621/post
import gleam/dict
import gleam/http
import gleam/http/request
import gleam/http/response
import gleam/json
import gleam/option.{None, Some}
import gleam/string
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

// Real deleted post from e926: file and preview urls are null.
const deleted_post =
  "{\"id\":6804412,\"created_at\":\"2026-10-24T08:28:18.262-04:00\",\"updated_at\":\"2026-10-24T09:09:43.882-04:00\",\"change_seq\":80629079,\"files\":{\"meta\":{\"md5\":\"db962e1f2b61a5a1be749abbc26fbdd8\",\"ext\":\"png\",\"size\":19947,\"duration\":null,\"has_sample\":true},\"original\":{\"width\":954,\"height\":886,\"url\":null},\"preview\":{\"width\":276,\"height\":256,\"jpg\":null,\"webp\":null},\"sample\":{\"width\":915,\"height\":850,\"jpg\":null,\"webp\":null}},\"uploader_id\":2613072,\"uploader_name\":\"Drawer_Pix\",\"approver_id\":null,\"stats\":{\"score\":{\"up\":1,\"down\":-1,\"total\":0},\"fav_count\":0,\"is_favorited\":false,\"vote\":0,\"comment_count\":0,\"hotness\":4150.103931162446},\"flags\":{\"pending\":false,\"flagged\":false,\"note_locked\":false,\"status_locked\":false,\"rating_locked\":false,\"deleted\":true},\"has\":{\"parent\":false,\"children\":false,\"active_children\":false,\"notes\":false,\"sample\":true},\"relationships\":{\"parent_id\":null,\"children\":[]},\"pools\":[],\"rating\":\"s\",\"locked_tags\":[],\"sources\":[],\"description\":\"\",\"tags\":[\"black_room\",\"cloud\",\"door\"]}"

// Real video post: `files.video` with samples and variants.
const video_post =
  "{\"id\":6800735,\"created_at\":\"2026-10-22T20:15:02.048-04:00\",\"updated_at\":\"2026-10-24T10:00:13.769-04:00\",\"change_seq\":80506153,\"files\":{\"meta\":{\"md5\":\"398f753794efc3bb8a9cfd4a2e4c3da6\",\"ext\":\"webm\",\"size\":292094,\"duration\":3.003,\"has_sample\":true},\"original\":{\"width\":914,\"height\":1280,\"url\":\"https://static1.e926.net/data/39/8f/398f753794efc3bb8a9cfd4a2e4c3da6.webm\"},\"preview\":{\"width\":256,\"height\":359,\"jpg\":\"https://static1.e926.net/data/preview/39/8f/398f753794efc3bb8a9cfd4a2e4c3da6.jpg\",\"webp\":\"https://static1.e926.net/data/preview/39/8f/398f753794efc3bb8a9cfd4a2e4c3da6.webp\"},\"sample\":{\"width\":850,\"height\":1190,\"jpg\":\"https://static1.e926.net/data/sample/39/8f/398f753794efc3bb8a9cfd4a2e4c3da6.jpg\",\"webp\":\"https://static1.e926.net/data/sample/39/8f/398f753794efc3bb8a9cfd4a2e4c3da6.webp\"},\"video\":{\"has\":true,\"original\":{\"fps\":29.97,\"codec\":\"vp9\",\"size\":292094,\"width\":914,\"height\":1280,\"url\":\"https://static1.e926.net/data/39/8f/398f753794efc3bb8a9cfd4a2e4c3da6.webm\"},\"variants\":{\"mp4\":{\"codec\":\"avc1.4D401E\",\"fps\":29.97,\"size\":168408,\"width\":914,\"height\":1280,\"url\":\"https://static1.e926.net/data/sample/39/8f/398f753794efc3bb8a9cfd4a2e4c3da6_alt.mp4\"}},\"samples\":{\"480p\":{\"fps\":29.97,\"size\":126248,\"codec\":\"avc1.4D401E\",\"width\":686,\"height\":960,\"url\":\"https://static1.e926.net/data/sample/39/8f/398f753794efc3bb8a9cfd4a2e4c3da6_480p.mp4\"},\"720p\":{\"fps\":29.97,\"size\":135295,\"codec\":\"avc1.4D401E\",\"width\":720,\"height\":1008,\"url\":\"https://static1.e926.net/data/sample/39/8f/398f753794efc3bb8a9cfd4a2e4c3da6_720p.mp4\"}}}},\"uploader_id\":1915431,\"uploader_name\":\"7777Playdog\",\"approver_id\":null,\"stats\":{\"score\":{\"up\":52,\"down\":-2,\"total\":50},\"fav_count\":59,\"is_favorited\":false,\"vote\":0,\"comment_count\":1,\"hotness\":4151.501058078804},\"flags\":{\"pending\":false,\"flagged\":false,\"note_locked\":false,\"status_locked\":false,\"rating_locked\":false,\"deleted\":false},\"has\":{\"parent\":false,\"children\":false,\"active_children\":false,\"notes\":false,\"sample\":true},\"relationships\":{\"parent_id\":null,\"children\":[]},\"pools\":[],\"rating\":\"s\",\"locked_tags\":[],\"sources\":[\"https://x.com/scrimblocrimbo/status/2013725888693628950\"],\"description\":\"\",\"tags\":[\"2d_animation\",\"animated\",\"anthro\"]}"

pub fn decode_post_test() {
  let assert Ok(post) = json.parse(deleted_post, post.e6_post_decoder())
  assert post.id == 6_804_412
  assert post.flags.deleted
  assert post.files.original.url == None
  assert post.files.preview.jpg == None
  assert post.files.video == None
}

pub fn decode_posts_response_test() {
  let body = "[" <> deleted_post <> "," <> video_post <> "]"
  let assert Ok([_, video]) = json.parse(body, post.e6_posts_response_decoder())
  assert video.id == 6_800_735
  let assert Some(v) = video.files.video
  assert dict.has_key(v.samples, "480p")
  assert dict.size(v.variants) > 0
}

pub fn decode_integer_duration_test() {
  let body =
    string.replace(deleted_post, "\"duration\":null", "\"duration\":15")
  let assert Ok(post) = json.parse(body, post.e6_post_decoder())
  assert post.files.meta.duration == Some(15.0)
}

pub fn new_custom_test() {
  let assert Ok(client.E6Client(inner:)) =
    client.new_custom("http://localhost:3000/", "user", "key")
  assert inner.host == "localhost"
  assert inner.port == Some(3000)
  assert inner.scheme == http.Http
  assert request.get_header(inner, "user-agent")
    == Ok("Gle621/1.0 (by user on localhost)")

  let assert Ok(client.E6Client(inner:)) =
    client.new_custom("https://booru.example.com", "user", "key")
  assert inner.port == None
  assert inner.scheme == http.Https
}

pub fn new_custom_invalid_url_test() {
  assert client.new_custom("booru.example.com", "u", "k") == Error(Nil)
  assert client.new_custom("ftp://booru.example.com", "u", "k") == Error(Nil)
  assert client.new_custom("https://booru.example.com/api", "u", "k")
    == Error(Nil)
}

pub fn posts_request_test() {
  let req = gle621.posts_request(client.new_safe("user", "key"), "kirby", 500)
  assert req.host == "e926.net"
  assert req.path == "/posts.json"
  assert request.get_query(req)
    == Ok([#("tags", "kirby"), #("limit", "320"), #("v2", "true")])
}

pub fn next_page_request_test() {
  let first = gle621.posts_request(client.new("user", "key"), "kirby", 2)
  let assert Ok(posts) =
    gle621.decode_posts(
      response.new(200) |> response.set_body("[" <> video_post <> "]"),
    )
  let assert Some(second) = gle621.next_page_request(first, posts)
  assert request.get_query(second)
    == Ok([
      #("tags", "kirby"),
      #("limit", "2"),
      #("v2", "true"),
      #("page", "b6800735"),
    ])
  // the cursor is replaced, not appended
  let assert Some(third) = gle621.next_page_request(second, posts)
  assert request.get_query(third) == request.get_query(second)
  assert gle621.next_page_request(first, []) == None
}

pub fn decode_unexpected_status_test() {
  let resp = response.new(404) |> response.set_body("not found")
  assert gle621.decode_post(resp)
    == Error(gle621.UnexpectedStatus(404, "not found"))
}

pub fn decode_invalid_body_test() {
  let resp = response.new(200) |> response.set_body("{}")
  let assert Error(gle621.InvalidBody(_)) = gle621.decode_post(resp)
}
