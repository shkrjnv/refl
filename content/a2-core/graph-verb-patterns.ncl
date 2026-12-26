# CEFR A2 core, batch 7: prerequisites (docs/17, «Партия 6»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.verb-pattern.to-infinitive" "en.gram.would-like",
    requires "en.gram.verb-pattern.to-infinitive" "en.gram.past-simple.did",
    requires "en.gram.verb-pattern.ing" "en.gram.verb-pattern.to-infinitive",
    requires "en.gram.verb-pattern.ing" "en.gram.present-continuous.affirmative",
    requires "en.gram.verb-pattern.object-to" "en.gram.verb-pattern.to-infinitive",
    requires "en.gram.verb-pattern.object-to" "en.gram.pronoun.object",
    requires "en.gram.verb-pattern.preposition-ing" "en.gram.verb-pattern.ing",
    requires "en.gram.verb-pattern.purpose" "en.gram.verb-pattern.to-infinitive",
    requires "en.gram.adjective.ed-ing" "en.gram.verb.linking-adjective",
  ],
} | s.File
