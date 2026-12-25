# CEFR A2 core, batch 3: prerequisites (docs/17, «Партия 2»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.future.going-to" "en.gram.present-continuous.affirmative",
    requires "en.gram.future.going-to" "en.gram.present-continuous.questions",
    requires "en.gram.future.will" "en.gram.can.ability",
    requires "en.gram.future.will" "en.gram.present-simple.questions",
    requires "en.gram.future.will-vs-going-to" "en.gram.future.will",
    requires "en.gram.future.will-vs-going-to" "en.gram.future.going-to",
    requires "en.gram.future.present-continuous" "en.gram.present-continuous.questions",
    requires "en.gram.future.present-continuous" "en.gram.future.will",
    requires "en.gram.future.time-clause" "en.gram.future.will",
    requires "en.gram.future.time-clause" "en.gram.present-simple.third-person-s",
    requires "en.gram.future.time-clause" "en.gram.present-simple.negative",
  ],
} | s.File
