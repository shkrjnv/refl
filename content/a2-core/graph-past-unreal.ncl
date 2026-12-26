# CEFR A2 core, batch 11: prerequisites (docs/17, «Партия 11»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.conditional.third" "en.gram.conditional.second",
    requires "en.gram.conditional.third" "en.gram.perfect.past-perfect",
    requires "en.gram.conditional.mixed" "en.gram.conditional.third",
    requires "en.gram.conditional.wish-past" "en.gram.conditional.wish",
    requires "en.gram.conditional.wish-past" "en.gram.conditional.third",
    requires "en.gram.modal.should-have" "en.gram.modal.should",
    requires "en.gram.modal.should-have" "en.gram.perfect.participle",
    requires "en.gram.modal.must-cant-have" "en.gram.modal.must-cant",
    requires "en.gram.modal.must-cant-have" "en.gram.modal.may-might",
    requires "en.gram.modal.must-cant-have" "en.gram.perfect.participle",
    requires "en.gram.passive.have-something-done" "en.gram.passive.basic",
    requires "en.gram.passive.have-something-done" "en.gram.perfect.participle",
  ],
} | s.File
