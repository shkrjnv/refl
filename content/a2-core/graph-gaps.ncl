# CEFR A2 core, batch 2: prerequisites (docs/17, «Партия 10»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.possessive.pronouns" "en.gram.possessive.adjectives",
    requires "en.gram.possessive.pronouns" "en.gram.pronoun.object",
    requires "en.gram.present.simple-vs-continuous" "en.gram.present-simple.third-person-s",
    requires "en.gram.present.simple-vs-continuous" "en.gram.present-simple.questions",
    requires "en.gram.present.simple-vs-continuous" "en.gram.present-continuous.questions",
    requires "en.gram.present.state-verbs" "en.gram.present.simple-vs-continuous",
    requires "en.gram.would-like" "en.gram.present-simple.questions",
    requires "en.gram.question.subject" "en.gram.question.words",
    requires "en.gram.question.subject" "en.gram.past-simple.did",
    requires "en.gram.verb.linking-adjective" "en.gram.adjective.position",
    requires "en.gram.verb.linking-adjective" "en.gram.present-simple.third-person-s",
    requires "en.gram.quantifier.every-all-most" "en.gram.noun.plural-regular",
    requires "en.gram.quantifier.every-all-most" "en.gram.present-simple.third-person-s",
    requires "en.gram.quantifier.every-all-most" "en.gram.noun.plural-irregular",
    requires "en.gram.comparison.same-like-different" "en.gram.be.present-affirmative",
    requires "en.gram.comparison.same-like-different" "en.gram.present-simple.questions",
    requires "en.gram.pronoun.reflexive" "en.gram.pronoun.object",
    requires "en.gram.pronoun.reflexive" "en.gram.past-simple.irregular",
    requires "en.gram.adverb.still-any-more" "en.gram.adverb.frequency",
    requires "en.gram.adverb.still-any-more" "en.gram.present-simple.negative",
    requires "en.gram.adverb.still-any-more" "en.gram.present-continuous.questions",
  ],
} | s.File
