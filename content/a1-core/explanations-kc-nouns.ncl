# CEFR A1 core: short explanations for nouns, pronouns and determiners.
# Draft until a person reviews the text (docs/02, «Вычитка и показ»).
let s = import "../lib/schema.ncl" in
let ids = import "lib/ids.ncl" in
let expl = fun kc_id name lang_code text ex_a ex_b =>
  {
    id = "expl.a1.%{name}.short.%{lang_code}",
    target = { kind = "kc", id = kc_id },
    depth = "short",
    lang = lang_code,
    body = text,
    examples = [{ text = ex_a }, { text = ex_b }],
    review = { status = "draft" },
  }
in
{
  explanations = [
    expl ids.kc.pronoun_subject "pronoun-subject" "en"
      "I am a student. They live in Tashkent. English needs the subject before the verb, even when the listener already knows who it is."
      "She works at a school." "We have two children.",
    expl ids.kc.pronoun_subject "pronoun-subject" "ru"
      "*I am a student. They live in Tashkent.* В английском подлежащее стоит перед глаголом, даже если собеседник уже знает, о ком речь."
      "She works at a school." "We have two children.",
    expl ids.kc.pronoun_subject "pronoun-subject" "uz"
      "*I am a student. They live in Tashkent.* Ingliz tilida ega har doim feʼldan oldin turadi, hatto kim haqida gapirilayotgani maʼlum boʻlsa ham."
      "She works at a school." "We have two children.",

    expl ids.kc.pronoun_object "pronoun-object" "en"
      "I call her every evening. This gift is for them. The object pronoun comes after the verb or preposition."
      "Please help us." "I like him.",
    expl ids.kc.pronoun_object "pronoun-object" "ru"
      "*I call her every evening. This gift is for them.* Дополнение-местоимение стоит после глагола или предлога."
      "Please help us." "I like him.",
    expl ids.kc.pronoun_object "pronoun-object" "uz"
      "*I call her every evening. This gift is for them.* Toʻldiruvchi olmoshi feʼl yoki predlogdan keyin turadi."
      "Please help us." "I like him.",

    expl ids.kc.possessive_adjectives "possessive-adjectives" "en"
      "This is my book. Her children are at school. The possessive adjective stands before the noun and stays the same with plural nouns."
      "Our house is small." "Their car is new.",
    expl ids.kc.possessive_adjectives "possessive-adjectives" "ru"
      "*This is my book. Her children are at school.* Притяжательное местоимение стоит перед существительным и не меняется при множественном числе."
      "Our house is small." "Their car is new.",
    expl ids.kc.possessive_adjectives "possessive-adjectives" "uz"
      "*This is my book. Her children are at school.* Egalik olmoshi ot oldida turadi va otning koʻplikda boʻlishi bilan oʻzgarmaydi."
      "Our house is small." "Their car is new.",

    expl ids.kc.possessive_s "possessive-s" "en"
      "This is Amina's bag. The children's room is upstairs. Add 's to a person or animal; for things, use of: the door of the car."
      "My brother's phone is new." "The colour of the wall is white.",
    expl ids.kc.possessive_s "possessive-s" "ru"
      "*This is Amina's bag. The children's room is upstairs.* К человеку или животному добавляем 's; для вещей используем of: *the door of the car*."
      "My brother's phone is new." "The colour of the wall is white.",
    expl ids.kc.possessive_s "possessive-s" "uz"
      "*This is Amina's bag. The children's room is upstairs.* Odam yoki hayvonga 's qoʻshiladi; narsalar uchun of ishlatiladi: *the door of the car*."
      "My brother's phone is new." "The colour of the wall is white.",

    expl ids.kc.plural_regular "plural-regular" "en"
      "One book, two books. One box, two boxes. Add -s; add -es after s, x, ch, sh; a consonant + y becomes -ies."
      "three cats" "five boxes",
    expl ids.kc.plural_regular "plural-regular" "ru"
      "*One book, two books. One box, two boxes.* Добавляем -s; после s, x, ch, sh — -es; согласная + y переходит в -ies."
      "three cats" "five boxes",
    expl ids.kc.plural_regular "plural-regular" "uz"
      "*One book, two books. One box, two boxes.* -s qoʻshiladi; s, x, ch, sh dan keyin -es; undosh + y -ies ga aylanadi."
      "three cats" "five boxes",

    expl ids.kc.plural_irregular "plural-irregular" "en"
      "One man, two men. One child, two children. Some plurals do not take -s; learn them as pairs."
      "my feet" "three people",
    expl ids.kc.plural_irregular "plural-irregular" "ru"
      "*One man, two men. One child, two children.* Некоторые существительные образуют множественное число не через -s; учите их парами."
      "my feet" "three people",
    expl ids.kc.plural_irregular "plural-irregular" "uz"
      "*One man, two men. One child, two children.* Baʼzi otlar koʻplikda -s olmaydi; ularni juft holda yodlang."
      "my feet" "three people",

    expl ids.kc.demonstratives "demonstratives" "en"
      "This book is new. These books are old. Use this/these for things near you and that/those for things far away; this/that with one thing, these/those with more than one."
      "That house is big." "Those apples are sweet.",
    expl ids.kc.demonstratives "demonstratives" "ru"
      "*This book is new. These books are old.* This/these — о том, что рядом, that/those — о том, что далеко; this/that — с одним предметом, these/those — с несколькими."
      "That house is big." "Those apples are sweet.",
    expl ids.kc.demonstratives "demonstratives" "uz"
      "*This book is new. These books are old.* this/these yaqindagi, that/those uzoqdagi narsalar uchun; this/that bitta narsa bilan, these/those bir nechta narsa bilan ishlatiladi."
      "That house is big." "Those apples are sweet.",
  ],
} | s.File
