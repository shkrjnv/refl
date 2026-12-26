# CEFR A2 core, batch 8: prerequisites (docs/17, «Партия 7»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.conditional.first" "en.gram.future.time-clause",
    requires "en.gram.conditional.first" "en.gram.future.will",
    requires "en.gram.conditional.second" "en.gram.conditional.first",
    requires "en.gram.conditional.second" "en.gram.past-simple.did",
    requires "en.gram.conditional.wish" "en.gram.conditional.second",
    requires "en.gram.conditional.unless" "en.gram.conditional.first",
  ],
} | s.File
