# CEFR A2 core, batch 9: prerequisites (docs/17, «Партия 8»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.passive.basic" "en.gram.perfect.participle",
    requires "en.gram.passive.basic" "en.gram.be.past",
    requires "en.gram.passive.modal" "en.gram.passive.basic",
    requires "en.gram.passive.modal" "en.gram.modal.should",
    requires "en.gram.passive.modal" "en.gram.future.will",
    requires "en.gram.reported.statements" "en.gram.past-simple.did",
    requires "en.gram.reported.statements" "en.gram.modal.could-ability",
    requires "en.gram.reported.say-tell" "en.gram.reported.statements",
    requires "en.gram.reported.say-tell" "en.gram.verb-pattern.object-to",
    requires "en.gram.reported.indirect-questions" "en.gram.present-simple.questions",
    requires "en.gram.reported.indirect-questions" "en.gram.reported.statements",
  ],
} | s.File
