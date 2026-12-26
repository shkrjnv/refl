# CEFR A2 core, batch 6: prerequisites (docs/17, «Партия 5»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.perfect.participle" "en.gram.past-simple.irregular",
    requires "en.gram.perfect.experience" "en.gram.perfect.participle",
    requires "en.gram.perfect.result" "en.gram.perfect.participle",
    requires "en.gram.perfect.result" "en.gram.perfect.experience",
    requires "en.gram.perfect.for-since" "en.gram.perfect.participle",
    requires "en.gram.perfect.for-since" "en.gram.present.state-verbs",
    requires "en.gram.perfect.or-past" "en.gram.perfect.experience",
    requires "en.gram.perfect.or-past" "en.gram.perfect.result",
    requires "en.gram.perfect.or-past" "en.gram.perfect.for-since",
    requires "en.gram.perfect.or-past" "en.gram.past-simple.did",
    requires "en.gram.perfect.continuous" "en.gram.perfect.for-since",
    requires "en.gram.perfect.continuous" "en.gram.present-continuous.affirmative",
    requires "en.gram.perfect.continuous" "en.gram.present.state-verbs",
    requires "en.gram.perfect.past-perfect" "en.gram.perfect.result",
    requires "en.gram.perfect.past-perfect" "en.gram.past-simple.irregular",
    requires "en.gram.perfect.past-perfect" "en.gram.past-continuous.when-while",
  ],
} | s.File
