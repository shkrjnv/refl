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
      "*I have a brother. She has a cat.* To say what someone owns or has, English uses *have*. With *I, you, we, they* it's *have*; with *he, she, it* it becomes *has*."
      "We have two children and one cat who thinks she's a child." "My father has a red car.",
    expl ids.kc.have_has "have-has" "ru"
      "*I have a brother. She has a cat.* Русское «у меня есть» по-английски звучит как «я имею»: *I have*. С *I, you, we, they* говорим *have*, с *he, she, it* говорим *has*."
      "We have two children and one cat who thinks she's a child." "My father has a red car.",
    expl ids.kc.have_has "have-has" "uz"
      "*I have a brother. She has a cat.* «Menda bor» inglizchada «men egaman» kabi aytiladi: *I have*. *I, you, we, they* bilan *have*, *he, she, it* bilan *has*."
      "We have two children and one cat who thinks she's a child." "My father has a red car.",

    expl ids.kc.short_answers "short-answers" "en"
      "*Do you like tea? Yes, I do.* A bare *Yes* is fine but sounds a bit sharp. People usually repeat the person and the helper from the question: *Is she at home? No, she isn't.* The main verb isn't repeated: *Yes, I do*, not *Yes, I like*."
      "Can you swim? Yes, I can." "Are they ready? No, they aren't. They never are.",
    expl ids.kc.short_answers "short-answers" "ru"
      "*Do you like tea? Yes, I do.* Ответить одним *Yes* можно, но звучит резковато. Обычно повторяют «кто» и помощника из вопроса: *Is she at home? No, she isn't.* Сам глагол не повторяют: *Yes, I do*, а не *Yes, I like*."
      "Can you swim? Yes, I can." "Are they ready? No, they aren't. They never are.",
    expl ids.kc.short_answers "short-answers" "uz"
      "*Do you like tea? Yes, I do.* Faqat *Yes* deyish mumkin, lekin biroz keskin eshitiladi. Odatda savoldagi kim va yordamchi soʻz takrorlanadi: *Is she at home? No, she isn't.* Asosiy feʼl takrorlanmaydi: *Yes, I do* deymiz, *Yes, I like* emas."
      "Can you swim? Yes, I can." "Are they ready? No, they aren't. They never are.",

    expl ids.kc.lets "lets" "en"
      "*Let's go to the park.* *Let's* means you are suggesting doing something together, and the verb after it comes straight from the dictionary. Changed your mind? *Let's not wait.*"
      "Let's have lunch, I'm starving." "Let's not take the bus, it's always late.",
    expl ids.kc.lets "lets" "ru"
      "*Let's go to the park.* *Let's* значит «давай сделаем вместе», и дальше идёт глагол из словаря. Передумали? *Let's not wait.*"
      "Let's have lunch, I'm starving." "Let's not take the bus, it's always late.",
    expl ids.kc.lets "lets" "uz"
      "*Let's go to the park.* *Let's* «keling, birga qilaylik» degani, undan keyin feʼl lugʻatdagidek keladi. Fikringiz oʻzgardimi? *Let's not wait.*"
      "Let's have lunch, I'm starving." "Let's not take the bus, it's always late.",

    expl ids.kc.verb_preposition "verb-preposition" "en"
      "*I listen to music. Look at the board.* Some verbs never go out without their preposition: *listen to, look at, wait for, talk to*. It's easy to lose the little word, so learn each verb together with it, as if it were one word."
      "We are waiting for the bus, again." "Can I talk to you for a minute?",
    expl ids.kc.verb_preposition "verb-preposition" "ru"
      "*I listen to music. Look at the board.* Некоторые глаголы не ходят без своего предлога: *listen to, look at, wait for, talk to*. По-русски «слушаю музыку» обходится без него, поэтому *to* так легко потерять. Учите такой глагол вместе с предлогом, как одно слово."
      "We are waiting for the bus, again." "Can I talk to you for a minute?",
    expl ids.kc.verb_preposition "verb-preposition" "uz"
      "*I listen to music. Look at the board.* Baʼzi feʼllar oʻz predlogisiz yurmaydi: *listen to, look at, wait for, talk to*. Oʻzbekchada «musiqa tinglayman» deymiz, predlog kerak emas, shuning uchun *to* oson tushib qoladi. Bunday feʼlni predlogi bilan birga, bitta soʻzdek yodlang."
      "We are waiting for the bus, again." "Can I talk to you for a minute?",

    expl ids.kc.whose "whose" "en"
      "*Whose bag is this? It's Lola's.* *Whose* asks who the owner is, and the noun follows it straight away: *Whose shoes are these?* The question usually comes up when someone has just tripped over them."
      "Whose shoes are these, in the middle of the hall?" "Whose car is that?",
    expl ids.kc.whose "whose" "ru"
      "*Whose bag is this? It's Lola's.* *Whose* значит «чей» и спрашивает, кто хозяин. Существительное идёт сразу за ним: *Whose shoes are these?* Обычно этот вопрос звучит, когда кто-то только что об эти туфли споткнулся."
      "Whose shoes are these, in the middle of the hall?" "Whose car is that?",
    expl ids.kc.whose "whose" "uz"
      "*Whose bag is this? It's Lola's.* *Whose* «kimning» degani, egasini soʻraydi. Ot undan keyin darhol keladi: *Whose shoes are these?* Bu savol odatda kimdir oyoq kiyimga qoqilib ketgandan keyin beriladi."
      "Whose shoes are these, in the middle of the hall?" "Whose car is that?",

  ],
} | s.File
