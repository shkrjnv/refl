# Unpaired marks in every language: an open `*`, a `**` closed by `*`, a
# `***` closed by `**`, and an open mark in a hint. Fails with
# `markup-unbalanced` only: a text whose marks do not pair is not checked
# for English outside them.
let b = import "../lib/base.ncl" in
let expl = fun record_id language text =>
  {
    id = record_id,
    target = { kind = "kc", id = "en.k.a" },
    depth = "short",
    lang = language,
    body = text,
    review = { status = "draft" },
  }
in
let with_hint = fun text item =>
  std.record.update "slots" (std.array.map (fun s => s & { hint = text }) item.slots) item
in
{
  subjects = b.subjects,
  kcs = b.kcs,
  edges = b.edges,
  misconceptions = b.misconceptions,
  instructions = b.instructions,
  explanations =
    b.explanations
    @ [
      expl "e.a.open.ru" "ru" "С *I говорим am.",
      expl "e.a.strong.uz" "uz" "**am* kerak.",
      expl "e.a.triple.en" "en" "Say ***am** here.",
    ],
  items = [
    b.gap {},
    with_hint { en = "Use *a here." } (b.gap { id = "it.hint" }),
  ],
}
