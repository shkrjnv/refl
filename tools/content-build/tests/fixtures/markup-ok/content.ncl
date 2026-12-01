# Well-marked texts pass: a key form `**…**` inside `*…*`, `***…***`, an
# English word inside «…» quotes, one Latin letter, a contrast after «а не»,
# a marked hint. uz and en are not checked for English outside markup.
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
      expl "e.a.nested.ru" "ru" "*I **am** hungry.* По-русски «я голоден» — целое предложение." & { l1_contrast = "Между *I* и *hungry* стоит ***am***." },
      expl "e.a.quoted.ru" "ru" "Слово «*hello*» значит «привет», пункт I — первый." & { l1_contrast = "Говорим *some advice*, а не *an advice*." },
      expl "e.a.plain.uz" "uz" "*I **am** hungry.* Oʻzbekchada «men ochman» deyiladi, am kerak emas." & { l1_contrast = "Bu yerda am, is yoki are keladi." },
      expl "e.a.plain.en" "en" "*I **am** hungry.* In English am stands between I and hungry.",
    ],
  items = [
    b.gap {},
    with_hint { ru = "Перед *cat* нужен ***a***.", uz = "cat oldidan a kerak.", en = "Think of the article." } (b.gap { id = "it.hint" }),
  ],
}
