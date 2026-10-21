import gleam/dynamic
import gleam/dynamic/decode.{type Decoder}
import gleam/option.{type Option}

pub type E6File {
  E6File(
    width: Int,
    height: Int,
    ext: String,
    size: Int,
    md5: String,
    url: String,
  )
}

pub type E6Preview {
  E6Preview(width: Int, height: Int, url: String, alt: String)
}

pub type E6Sample {
  E6Sample(
    has: Bool,
    width: Int,
    height: Int,
    url: Option(String),
    alt: Option(String),
    alternates: dynamic.Dynamic,
    // {} or future content
  )
}

pub type E6Score {
  E6Score(up: Int, down: Int, total: Int)
}

pub type E6Tags {
  E6Tags(
    general: List(String),
    artist: List(String),
    contributor: List(String),
    copyright: List(String),
    character: List(String),
    species: List(String),
    invalid: List(String),
    meta: List(String),
    lore: List(String),
  )
}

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

pub type E6Relationships {
  E6Relationships(
    parent_id: Option(Int),
    has_children: Bool,
    has_active_children: Bool,
    children: List(Int),
  )
}

pub type E6Post {
  E6Post(
    id: Int,
    created_at: String,
    updated_at: String,
    file: E6File,
    preview: E6Preview,
    sample: E6Sample,
    score: E6Score,
    tags: E6Tags,
    locked_tags: List(String),
    change_seq: Int,
    flags: E6Flags,
    rating: String,
    // "s", "q", "e", "x"
    fav_count: Int,
    sources: List(String),
    pools: List(Int),
    relationships: E6Relationships,
    approver_id: Option(Int),
    uploader_id: Int,
    uploader_name: String,
    description: String,
    comment_count: Int,
    is_favorited: Bool,
    has_notes: Bool,
    duration: Option(Float),
  )
}

pub fn e6_file_decoder() -> Decoder(E6File) {
  use width <- decode.field("width", decode.int)
  use height <- decode.field("height", decode.int)
  use ext <- decode.field("ext", decode.string)
  use size <- decode.field("size", decode.int)
  use md5 <- decode.field("md5", decode.string)
  use url <- decode.field("url", decode.string)
  decode.success(E6File(width:, height:, ext:, size:, md5:, url:))
}

pub fn e6_preview_decoder() -> Decoder(E6Preview) {
  use width <- decode.field("width", decode.int)
  use height <- decode.field("height", decode.int)
  use url <- decode.field("url", decode.string)
  use alt <- decode.field("alt", decode.string)
  decode.success(E6Preview(width:, height:, url:, alt:))
}

pub fn e6_sample_decoder() -> Decoder(E6Sample) {
  use has <- decode.field("has", decode.bool)
  use width <- decode.field("width", decode.int)
  use height <- decode.field("height", decode.int)
  use url <- decode.field("url", decode.optional(decode.string))
  use alt <- decode.field("alt", decode.optional(decode.string))
  use alternates <- decode.field("alternates", decode.dynamic)
  decode.success(E6Sample(has:, width:, height:, url:, alt:, alternates:))
}

pub fn e6_score_decoder() -> Decoder(E6Score) {
  use up <- decode.field("up", decode.int)
  use down <- decode.field("down", decode.int)
  use total <- decode.field("total", decode.int)
  decode.success(E6Score(up:, down:, total:))
}

pub fn e6_tags_decoder() -> Decoder(E6Tags) {
  use general <- decode.field("general", decode.list(decode.string))
  use artist <- decode.field("artist", decode.list(decode.string))
  use contributor <- decode.field("contributor", decode.list(decode.string))
  use copyright <- decode.field("copyright", decode.list(decode.string))
  use character <- decode.field("character", decode.list(decode.string))
  use species <- decode.field("species", decode.list(decode.string))
  use invalid <- decode.field("invalid", decode.list(decode.string))
  use meta <- decode.field("meta", decode.list(decode.string))
  use lore <- decode.field("lore", decode.list(decode.string))
  decode.success(E6Tags(
    general:,
    artist:,
    contributor:,
    copyright:,
    character:,
    species:,
    invalid:,
    meta:,
    lore:,
  ))
}

pub fn e6_flags_decoder() -> Decoder(E6Flags) {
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

pub fn e6_relationships_decoder() -> Decoder(E6Relationships) {
  use parent_id <- decode.field("parent_id", decode.optional(decode.int))
  use has_children <- decode.field("has_children", decode.bool)
  use has_active_children <- decode.field("has_active_children", decode.bool)
  use children <- decode.field("children", decode.list(decode.int))
  decode.success(E6Relationships(
    parent_id:,
    has_children:,
    has_active_children:,
    children:,
  ))
}

pub fn e6_post_decoder() -> Decoder(E6Post) {
  use id <- decode.field("id", decode.int)
  use created_at <- decode.field("created_at", decode.string)
  use updated_at <- decode.field("updated_at", decode.string)
  use file <- decode.field("file", e6_file_decoder())
  use preview <- decode.field("preview", e6_preview_decoder())
  use sample <- decode.field("sample", e6_sample_decoder())
  use score <- decode.field("score", e6_score_decoder())
  use tags <- decode.field("tags", e6_tags_decoder())
  use locked_tags <- decode.field("locked_tags", decode.list(decode.string))
  use change_seq <- decode.field("change_seq", decode.int)
  use flags <- decode.field("flags", e6_flags_decoder())
  use rating <- decode.field("rating", decode.string)
  use fav_count <- decode.field("fav_count", decode.int)
  use sources <- decode.field("sources", decode.list(decode.string))
  use pools <- decode.field("pools", decode.list(decode.int))
  use relationships <- decode.field("relationships", e6_relationships_decoder())
  use approver_id <- decode.field("approver_id", decode.optional(decode.int))
  use uploader_id <- decode.field("uploader_id", decode.int)
  use uploader_name <- decode.field("uploader_name", decode.string)
  use description <- decode.field("description", decode.string)
  use comment_count <- decode.field("comment_count", decode.int)
  use is_favorited <- decode.field("is_favorited", decode.bool)
  use has_notes <- decode.field("has_notes", decode.bool)
  use duration <- decode.field("duration", decode.optional(decode.float))

  decode.success(E6Post(
    id:,
    created_at:,
    updated_at:,
    file:,
    preview:,
    sample:,
    score:,
    tags:,
    locked_tags:,
    change_seq:,
    flags:,
    rating:,
    fav_count:,
    sources:,
    pools:,
    relationships:,
    approver_id:,
    uploader_id:,
    uploader_name:,
    description:,
    comment_count:,
    is_favorited:,
    has_notes:,
    duration:,
  ))
}

pub fn e6_posts_response_decoder() -> Decoder(List(E6Post)) {
  decode.list(e6_post_decoder())
}
