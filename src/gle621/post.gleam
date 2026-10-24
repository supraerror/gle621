//// Posts in the v2 format of the e621 API (`?v2=true`).

import gleam/dict.{type Dict}
import gleam/dynamic/decode.{type Decoder}
import gleam/int
import gleam/option.{type Option}

/// Technical info about the original file.
pub type E6Meta {
  E6Meta(
    md5: String,
    ext: String,
    size: Int,
    duration: Option(Float),
    has_sample: Bool,
  )
}

/// The original file. `url` is `None` for deleted posts and for posts
/// hidden by the global blacklist.
pub type E6Original {
  E6Original(width: Int, height: Int, url: Option(String))
}

/// Used for both `preview` and `sample`.
pub type E6Image {
  E6Image(width: Int, height: Int, jpg: Option(String), webp: Option(String))
}

/// One encoding of a video.
pub type E6VideoFile {
  E6VideoFile(
    fps: Float,
    codec: String,
    size: Int,
    width: Int,
    height: Int,
    url: Option(String),
  )
}

/// Video files of a post, only present when the post is a video.
pub type E6Video {
  E6Video(
    has: Bool,
    original: E6VideoFile,
    // keyed by format, e.g. "mp4"
    variants: Dict(String, E6VideoFile),
    // keyed by resolution, e.g. "480p", "720p"
    samples: Dict(String, E6VideoFile),
  )
}

/// Every file of a post: original, thumbnail, sample and video.
pub type E6Files {
  E6Files(
    meta: E6Meta,
    original: E6Original,
    preview: E6Image,
    sample: E6Image,
    // only present on videos
    video: Option(E6Video),
  )
}

/// Up votes, down votes and their total.
pub type E6Score {
  E6Score(up: Int, down: Int, total: Int)
}

/// Popularity of a post. `vote` and `is_favorited` are for the
/// authenticated user.
pub type E6Stats {
  E6Stats(
    score: E6Score,
    fav_count: Int,
    is_favorited: Bool,
    vote: Int,
    comment_count: Int,
    hotness: Float,
  )
}

/// Moderation flags of a post.
pub type E6Flags {
  E6Flags(
    pending: Bool,
    flagged: Bool,
    note_locked: Bool,
    status_locked: Bool,
    rating_locked: Bool,
    deleted: Bool,
  )
}

/// What a post has: a parent, children, notes, a sample.
pub type E6Has {
  E6Has(
    parent: Bool,
    children: Bool,
    active_children: Bool,
    notes: Bool,
    sample: Bool,
  )
}

/// Parent and children post ids.
pub type E6Relationships {
  E6Relationships(parent_id: Option(Int), children: List(Int))
}

/// A post. `rating` is `"s"` (safe), `"q"` (questionable) or `"e"` (explicit).
pub type E6Post {
  E6Post(
    id: Int,
    created_at: String,
    updated_at: String,
    change_seq: Int,
    files: E6Files,
    uploader_id: Int,
    uploader_name: String,
    approver_id: Option(Int),
    stats: E6Stats,
    flags: E6Flags,
    has: E6Has,
    relationships: E6Relationships,
    pools: List(Int),
    rating: String,
    // "s", "q", "e"
    locked_tags: List(String),
    sources: List(String),
    description: String,
    // flat list, without tag categories
    tags: List(String),
  )
}

/// JSON numbers like `15` and `15.0` both decode to a Float.
fn number() -> Decoder(Float) {
  decode.one_of(decode.float, [decode.int |> decode.map(int.to_float)])
}

/// Decodes `files.meta`.
fn e6_meta_decoder() -> Decoder(E6Meta) {
  use md5 <- decode.field("md5", decode.string)
  use ext <- decode.field("ext", decode.string)
  use size <- decode.field("size", decode.int)
  use duration <- decode.field("duration", decode.optional(number()))
  use has_sample <- decode.field("has_sample", decode.bool)
  decode.success(E6Meta(md5:, ext:, size:, duration:, has_sample:))
}

/// Decodes `files.original`.
fn e6_original_decoder() -> Decoder(E6Original) {
  use width <- decode.field("width", decode.int)
  use height <- decode.field("height", decode.int)
  use url <- decode.field("url", decode.optional(decode.string))
  decode.success(E6Original(width:, height:, url:))
}

/// Decodes `files.preview` and `files.sample`.
fn e6_image_decoder() -> Decoder(E6Image) {
  use width <- decode.field("width", decode.int)
  use height <- decode.field("height", decode.int)
  use jpg <- decode.field("jpg", decode.optional(decode.string))
  use webp <- decode.field("webp", decode.optional(decode.string))
  decode.success(E6Image(width:, height:, jpg:, webp:))
}

/// Decodes one entry of `files.video`.
fn e6_video_file_decoder() -> Decoder(E6VideoFile) {
  use fps <- decode.field("fps", number())
  use codec <- decode.field("codec", decode.string)
  use size <- decode.field("size", decode.int)
  use width <- decode.field("width", decode.int)
  use height <- decode.field("height", decode.int)
  use url <- decode.field("url", decode.optional(decode.string))
  decode.success(E6VideoFile(fps:, codec:, size:, width:, height:, url:))
}

/// Decodes `files.video`.
fn e6_video_decoder() -> Decoder(E6Video) {
  let files = decode.dict(decode.string, e6_video_file_decoder())
  use has <- decode.field("has", decode.bool)
  use original <- decode.field("original", e6_video_file_decoder())
  use variants <- decode.field("variants", files)
  use samples <- decode.field("samples", files)
  decode.success(E6Video(has:, original:, variants:, samples:))
}

/// Decodes `files`.
fn e6_files_decoder() -> Decoder(E6Files) {
  use meta <- decode.field("meta", e6_meta_decoder())
  use original <- decode.field("original", e6_original_decoder())
  use preview <- decode.field("preview", e6_image_decoder())
  use sample <- decode.field("sample", e6_image_decoder())
  use video <- decode.optional_field(
    "video",
    option.None,
    decode.optional(e6_video_decoder()),
  )
  decode.success(E6Files(meta:, original:, preview:, sample:, video:))
}

/// Decodes `stats.score`.
fn e6_score_decoder() -> Decoder(E6Score) {
  use up <- decode.field("up", decode.int)
  use down <- decode.field("down", decode.int)
  use total <- decode.field("total", decode.int)
  decode.success(E6Score(up:, down:, total:))
}

/// Decodes `stats`.
fn e6_stats_decoder() -> Decoder(E6Stats) {
  use score <- decode.field("score", e6_score_decoder())
  use fav_count <- decode.field("fav_count", decode.int)
  use is_favorited <- decode.field("is_favorited", decode.bool)
  use vote <- decode.field("vote", decode.int)
  use comment_count <- decode.field("comment_count", decode.int)
  use hotness <- decode.field("hotness", number())
  decode.success(E6Stats(
    score:,
    fav_count:,
    is_favorited:,
    vote:,
    comment_count:,
    hotness:,
  ))
}

/// Decodes `flags`.
fn e6_flags_decoder() -> Decoder(E6Flags) {
  use pending <- decode.field("pending", decode.bool)
  use flagged <- decode.field("flagged", decode.bool)
  use note_locked <- decode.field("note_locked", decode.bool)
  use status_locked <- decode.field("status_locked", decode.bool)
  use rating_locked <- decode.field("rating_locked", decode.bool)
  use deleted <- decode.field("deleted", decode.bool)
  decode.success(E6Flags(
    pending:,
    flagged:,
    note_locked:,
    status_locked:,
    rating_locked:,
    deleted:,
  ))
}

/// Decodes `has`.
fn e6_has_decoder() -> Decoder(E6Has) {
  use parent <- decode.field("parent", decode.bool)
  use children <- decode.field("children", decode.bool)
  use active_children <- decode.field("active_children", decode.bool)
  use notes <- decode.field("notes", decode.bool)
  use sample <- decode.field("sample", decode.bool)
  decode.success(E6Has(parent:, children:, active_children:, notes:, sample:))
}

/// Decodes `relationships`.
fn e6_relationships_decoder() -> Decoder(E6Relationships) {
  use parent_id <- decode.field("parent_id", decode.optional(decode.int))
  use children <- decode.field("children", decode.list(decode.int))
  decode.success(E6Relationships(parent_id:, children:))
}

/// Decodes one post. Also the decoder for the whole response of
/// `/posts/{id}.json?v2=true`, which is not wrapped.
pub fn e6_post_decoder() -> Decoder(E6Post) {
  use id <- decode.field("id", decode.int)
  use created_at <- decode.field("created_at", decode.string)
  use updated_at <- decode.field("updated_at", decode.string)
  use change_seq <- decode.field("change_seq", decode.int)
  use files <- decode.field("files", e6_files_decoder())
  use uploader_id <- decode.field("uploader_id", decode.int)
  use uploader_name <- decode.field("uploader_name", decode.string)
  use approver_id <- decode.field("approver_id", decode.optional(decode.int))
  use stats <- decode.field("stats", e6_stats_decoder())
  use flags <- decode.field("flags", e6_flags_decoder())
  use has <- decode.field("has", e6_has_decoder())
  use relationships <- decode.field("relationships", e6_relationships_decoder())
  use pools <- decode.field("pools", decode.list(decode.int))
  use rating <- decode.field("rating", decode.string)
  use locked_tags <- decode.field("locked_tags", decode.list(decode.string))
  use sources <- decode.field("sources", decode.list(decode.string))
  use description <- decode.field("description", decode.string)
  use tags <- decode.field("tags", decode.list(decode.string))
  decode.success(E6Post(
    id:,
    created_at:,
    updated_at:,
    change_seq:,
    files:,
    uploader_id:,
    uploader_name:,
    approver_id:,
    stats:,
    flags:,
    has:,
    relationships:,
    pools:,
    rating:,
    locked_tags:,
    sources:,
    description:,
    tags:,
  ))
}

/// `/posts.json?v2=true` returns a bare list.
pub fn e6_posts_response_decoder() -> Decoder(List(E6Post)) {
  decode.list(e6_post_decoder())
}
