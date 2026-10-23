import e6post

pub fn is_explicit(post: e6post.E6Post) -> Bool {
  case post.rating {
    "e" -> True
    _ -> False
  }
}
