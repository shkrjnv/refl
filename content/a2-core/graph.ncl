# CEFR A2 core, batch 1: prerequisites (docs/17, «Партия 1»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
let contrasts = fun src dst => { kind = "contrasts", from = src, to = dst } in
{
  edges = [
    requires "en.gram.be.past" "en.gram.be.present-negative",
    requires "en.gram.be.past" "en.gram.be.present-questions",
    requires "en.gram.past-simple.regular" "en.gram.present-simple.affirmative",
    requires "en.gram.past-simple.irregular" "en.gram.past-simple.regular",
    requires "en.gram.past-simple.did" "en.gram.past-simple.irregular",
    requires "en.gram.past-simple.did" "en.gram.present-simple.negative",
    requires "en.gram.past-simple.did" "en.gram.present-simple.questions",
    requires "en.gram.past-continuous.form" "en.gram.be.past",
    requires "en.gram.past-continuous.form" "en.gram.present-continuous.questions",
    requires "en.gram.past-continuous.when-while" "en.gram.past-continuous.form",
    requires "en.gram.past-continuous.when-while" "en.gram.past-simple.irregular",
    requires "en.gram.used-to" "en.gram.past-simple.did",
    contrasts "en.gram.past-simple.regular" "en.gram.present-simple.affirmative",
    contrasts "en.gram.past-continuous.form" "en.gram.past-simple.irregular",
    contrasts "en.gram.past-continuous.form" "en.gram.present-continuous.affirmative",
  ],
} | s.File
