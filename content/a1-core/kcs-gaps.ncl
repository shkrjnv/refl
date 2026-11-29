# CEFR A1 core: topics added after checking the graph against Learner English
# (Swan & Smith, «Russian speakers», «Turkish speakers») and Azar, Basic
# English Grammar (ch. 2: have/has, short answers; ch. 7: listen to, look at).
let s = import "../lib/schema.ncl" in
let ids = import "lib/ids.ncl" in
let kc = fun kc_id kc_importance kc_title kc_rule kc_tags =>
  {
    id = kc_id,
    subject = "en",
    domain = "grammar",
    title = kc_title,
    level = "A1",
    importance = kc_importance,
    rule = kc_rule,
    tags = ["a1-core"] @ kc_tags,
  }
in
{
  kcs = [
    kc ids.kc.have_has 0.90
      { uz = "have / has: menda bor", ru = "have / has: у меня есть", en = "have / has: possession" }
      "I/you/we/they have, he/she/it has; no be before it (I have a car, not I am have a car)."
      ["l1-hard-uz", "l1-hard-ru"],
    kc ids.kc.short_answers 0.70
      { uz = "Qisqa javoblar: Yes, I do", ru = "Краткие ответы: Yes, I do", en = "Short answers: Yes, I do" }
      "Answer a yes/no question with a subject pronoun and the helper of the question: Do you…? Yes, I do. Is she…? No, she isn't."
      ["l1-hard-ru"],
    kc ids.kc.lets 0.50
      { uz = "Let's: birgalikda taklif", ru = "Let's: предложить сделать вместе", en = "Let's: suggestions" }
      "Let's + base verb suggests doing something together; the negative is Let's not + base verb."
      [],
    kc ids.kc.verb_preposition 0.60
      { uz = "Predlogli feʼllar: listen to, look at", ru = "Глаголы с предлогом: listen to, look at", en = "Verbs with prepositions: listen to, look at" }
      "Some verbs need a preposition before their object: listen to, look at, wait for, talk to."
      ["l1-hard-uz", "l1-hard-ru"],
    kc ids.kc.whose 0.40
      { uz = "whose: kimning?", ru = "whose: чей?", en = "whose: asking about the owner" }
      "Whose + noun asks who owns something: Whose bag is this? — It's Lola's."
      [],
  ],
} | s.File
