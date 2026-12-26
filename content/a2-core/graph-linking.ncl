# CEFR A2 core, batch 10: prerequisites (docs/17, «Партия 9»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.relative.who-which-that" "en.gram.present-simple.affirmative",
    requires "en.gram.relative.who-which-that" "en.gram.pronoun.object",
    requires "en.gram.relative.omission" "en.gram.relative.who-which-that",
    requires "en.gram.relative.where-whose" "en.gram.relative.omission",
    requires "en.gram.relative.where-whose" "en.gram.possessive.adjectives",
    requires "en.gram.linking.although-because-so" "en.gram.past-simple.did",
    requires "en.gram.linking.although-because-so" "en.gram.verb-pattern.preposition-ing",
    requires "en.gram.linking.so-such" "en.gram.adjective.position",
    requires "en.gram.linking.so-such" "en.gram.article.a-an-sound",
    requires "en.gram.question.tags" "en.gram.present-simple.questions",
    requires "en.gram.question.tags" "en.gram.be.present-questions",
    requires "en.gram.question.tags" "en.gram.past-simple.did",
  ],
} | s.File
