# Passes. Five live KCs in three depths of `requires`, with two KCs side by
# side in two of them: the test checks that no two share a place on the map.
let b = import "../lib/base.ncl" in
let kc = fun kc_id =>
  { id = kc_id, subject = "en", domain = "grammar", title = { ru = kc_id, en = kc_id }, level = "A1", importance = 0.5, rule = kc_id }
in
let live = std.array.map b.live_kc ["en.k.a", "en.k.b", "en.k.c", "en.k.d", "en.k.e"] in
{
  subjects = b.subjects,
  kcs = b.kcs @ [kc "en.k.c", kc "en.k.d", kc "en.k.e"],
  edges =
    b.edges
    @ [
      { kind = "requires", from = "en.k.c", to = "en.k.a" },
      { kind = "requires", from = "en.k.d", to = "en.k.b" },
      { kind = "requires", from = "en.k.e", to = "en.k.c" },
    ],
  misconceptions = b.misconceptions,
  instructions = b.instructions,
  explanations = b.explanations @ std.array.flat_map (fun l => l.explanations) live,
  items = std.array.flat_map (fun l => l.items) live,
}
