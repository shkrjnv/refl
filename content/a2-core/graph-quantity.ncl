# CEFR A2 core, batch 4: prerequisites (docs/17, «Партия 3»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.comparison.comparative" "en.gram.adjective.position",
    requires "en.gram.comparison.comparative" "en.gram.be.present-affirmative",
    requires "en.gram.comparison.superlative" "en.gram.comparison.comparative",
    requires "en.gram.comparison.superlative" "en.gram.article.second-mention",
    requires "en.gram.comparison.as-as" "en.gram.comparison.comparative",
    requires "en.gram.comparison.much-bigger" "en.gram.comparison.comparative",
    requires "en.gram.quantifier.few-little" "en.gram.quantifier.much-many",
    requires "en.gram.quantifier.few-little" "en.gram.noun.countability",
    requires "en.gram.degree.too-enough" "en.gram.adjective.position",
    requires "en.gram.degree.too-enough" "en.gram.quantifier.much-many",
    requires "en.gram.pronoun.indefinite" "en.gram.quantifier.some-any",
    requires "en.gram.pronoun.indefinite" "en.gram.present-simple.third-person-s",
    requires "en.gram.pronoun.indefinite" "en.gram.present-simple.negative",
    requires "en.gram.adverb.manner" "en.gram.adjective.position",
    requires "en.gram.adverb.manner" "en.gram.verb.linking-adjective",
  ],
} | s.File
