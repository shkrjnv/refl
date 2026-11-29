# CEFR A1 core: short explanations of the topics in kcs-gaps.ncl. English
# examples stay English in every language; the rule is in the learner's.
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
    expl ids.kc.have_has "have-has" "en"
      "I have a brother. She has a cat. Use have with I, you, we, they and has with he, she, it."
      "We have two children." "My father has a red car.",
    expl ids.kc.have_has "have-has" "ru"
      "*I have a brother. She has a cat.* «У меня есть» по-английски — I have: с I, you, we, they — have, с he, she, it — has."
      "We have two children." "My father has a red car.",
    expl ids.kc.have_has "have-has" "uz"
      "*I have a brother. She has a cat.* «Menda bor» inglizcha I have boʻladi: I, you, we, they bilan have, he, she, it bilan has."
      "We have two children." "My father has a red car.",

    expl ids.kc.short_answers "short-answers" "en"
      "Do you like tea? — Yes, I do. Is she at home? — No, she isn't. Answer with a pronoun and the helper from the question."
      "Can you swim? — Yes, I can." "Are they ready? — No, they aren't.",
    expl ids.kc.short_answers "short-answers" "ru"
      "*Do you like tea? — Yes, I do. Is she at home? — No, she isn't.* В кратком ответе повторяется вспомогательный глагол из вопроса вместе с местоимением, а не смысловой глагол."
      "Can you swim? — Yes, I can." "Are they ready? — No, they aren't.",
    expl ids.kc.short_answers "short-answers" "uz"
      "*Do you like tea? — Yes, I do. Is she at home? — No, she isn't.* Qisqa javobda savoldagi yordamchi feʼl olmosh bilan takrorlanadi, asosiy feʼl emas."
      "Can you swim? — Yes, I can." "Are they ready? — No, they aren't.",

    expl ids.kc.lets "lets" "en"
      "Let's go to the park. Let's not wait. Let's + base verb suggests doing something together."
      "Let's have lunch." "Let's not take the bus.",
    expl ids.kc.lets "lets" "ru"
      "*Let's go to the park. Let's not wait.* Let's + глагол в начальной форме — предложение сделать что-то вместе; отрицание — Let's not."
      "Let's have lunch." "Let's not take the bus.",
    expl ids.kc.lets "lets" "uz"
      "*Let's go to the park. Let's not wait.* Let's + feʼlning asosiy shakli birgalikda biror ish qilishni taklif qiladi; inkori — Let's not."
      "Let's have lunch." "Let's not take the bus.",

    expl ids.kc.verb_preposition "verb-preposition" "en"
      "I listen to music. Look at the board. Some verbs need a preposition before the person or thing: listen to, look at, wait for, talk to."
      "We are waiting for the bus." "Can I talk to you?",
    expl ids.kc.verb_preposition "verb-preposition" "ru"
      "*I listen to music. Look at the board.* Некоторым глаголам перед дополнением нужен предлог: listen to, look at, wait for, talk to. В русском его нет: «слушаю музыку»."
      "We are waiting for the bus." "Can I talk to you?",
    expl ids.kc.verb_preposition "verb-preposition" "uz"
      "*I listen to music. Look at the board.* Baʼzi feʼllardan keyin toʻldiruvchidan oldin predlog keladi: listen to, look at, wait for, talk to. Oʻzbekchada esa «musiqa tinglayman» deymiz."
      "We are waiting for the bus." "Can I talk to you?",

    expl ids.kc.whose "whose" "en"
      "Whose bag is this? — It's Lola's. Whose asks who owns something; the noun comes right after it."
      "Whose shoes are these?" "Whose car is that?",
    expl ids.kc.whose "whose" "ru"
      "*Whose bag is this? — It's Lola's.* Whose — «чей»: спрашивает о владельце, существительное идёт сразу после него."
      "Whose shoes are these?" "Whose car is that?",
    expl ids.kc.whose "whose" "uz"
      "*Whose bag is this? — It's Lola's.* Whose — «kimning»: egasini soʻraydi, ot undan keyin darhol keladi."
      "Whose shoes are these?" "Whose car is that?",
  ],
} | s.File
