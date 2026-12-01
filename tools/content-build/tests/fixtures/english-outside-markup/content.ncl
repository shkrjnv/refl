# Russian texts with English outside *…*: in a body, inside «…» quotes, as a
# key form **…** without *…*, in an l1_contrast, in a micro-explanation and
# in a hint. Fails with `english-outside-markup` only; the same text in uz
# and en passes.
let b = import "../lib/base.ncl" in
let expl = fun record_id about language text =>
  {
    id = record_id,
    target = about,
    depth = "short",
    lang = language,
    body = text,
    review = { status = "draft" },
  }
in
let kc = { kind = "kc", id = "en.k.a" } in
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
      expl "e.a.plain.ru" kc "ru" "С I — am, с he — is.",
      expl "e.a.quoted.ru" kc "ru" "Слово «hello» значит «привет».",
      expl "e.a.key.ru" kc "ru" "Ключевая форма — **am**.",
      expl "e.a.contrast.ru" kc "ru" "*I **am** hungry.*" & { l1_contrast = "По-русски There is не нужно." },
      expl "e.m.one.quoted.ru" { kind = "misconception", id = "en.m.one" } "ru" "Здесь нужно a cat, а не *cat*.",
      expl "e.a.plain.uz" kc "uz" "Oʻzbekchada «men ochman» deyiladi.",
      expl "e.a.plain.en" kc "en" "I am hungry.",
    ],
  items = [
    b.gap {},
    with_hint { ru = "Вспомните about артикли.", uz = "Artiklni eslang.", en = "Think of the article." } (b.gap { id = "it.hint" }),
  ],
}
