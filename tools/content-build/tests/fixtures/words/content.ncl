# Passes. Tasks that mention two words of the lexical bank (`words.ncl`).
let b = import "../lib/base.ncl" in
let live = std.array.map b.live_kc ["en.k.a", "en.k.b"] in
{
  subjects = b.subjects,
  kcs = b.kcs,
  edges = b.edges,
  misconceptions = b.misconceptions,
  instructions = b.instructions,
  explanations = b.explanations @ std.array.flat_map (fun l => l.explanations) live,
  items = std.array.flat_map (fun l => l.items) live,
}
