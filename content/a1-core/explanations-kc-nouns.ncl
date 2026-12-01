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
      "*I work at a school.* English verbs hardly change their endings, so the verb alone can't tell who is talking. That's why *I, you, he, she, we* or *they* stands in front of it every time, even when everyone knows who you mean."
      "She works at a school." "They live in Tashkent, near the metro.",
    expl ids.kc.pronoun_subject "pronoun-subject" "ru"
      "*I work at a school.* По-русски «работаю в школе» понятно и без «я»: окончание уже всё сказало. У английского глагола таких окончаний почти нет, поэтому *I, you, he, she, we, they* стоят перед ним всегда, даже если и так ясно, о ком речь."
      "She works at a school." "They live in Tashkent, near the metro.",
    expl ids.kc.pronoun_subject "pronoun-subject" "uz"
      "*I work at a school.* Oʻzbekchada «maktabda ishlayman» deyish yetarli, chunki *-man* qoʻshimchasi kimligini aytib turadi. Inglizcha feʼlda bunday qoʻshimcha deyarli yoʻq, shuning uchun *I, you, he, she, we, they* doim undan oldin turadi, hamma bilib tursa ham."
      "She works at a school." "They live in Tashkent, near the metro.",

    expl ids.kc.pronoun_object "pronoun-object" "en"
      "*I call her every evening.* After a verb, *she* turns into *her*, *he* into *him*, *we* into *us*, *they* into *them*. The same happens after a preposition: *This gift is for them.* It's *I like him*, not *I like he*."
      "Please help us." "My grandmother calls me every day, and I always pick up.",
    expl ids.kc.pronoun_object "pronoun-object" "ru"
      "*I call her every evening.* После глагола *she* превращается в *her*, *he* в *him*, *we* в *us*, *they* в *them*. После предлога тоже: *This gift is for them.* *I like him*, а не *I like he*: второе звучит примерно как «я люблю он»."
      "Please help us." "My grandmother calls me every day, and I always pick up.",
    expl ids.kc.pronoun_object "pronoun-object" "uz"
      "*I call her every evening.* Feʼldan keyin *she* *her* ga, *he* *him* ga, *we* *us* ga, *they* *them* ga aylanadi. Predlogdan keyin ham shunday: *This gift is for them.* *I like him* deymiz, *I like he* emas: bu «men u yaxshi koʻraman» degandek eshitiladi."
      "Please help us." "My grandmother calls me every day, and I always pick up.",

    expl ids.kc.possessive_adjectives "possessive-adjectives" "en"
      "*This is my book. Her children are at school.* *My, your, his, her, its, our, their* sit right before the noun and don't change for plurals: *her child*, *her children*. Choose *his* or *her* by the owner: *her brother* is a girl's brother."
      "Our house is small, but the kitchen is big." "Their car is new and already dirty.",
    expl ids.kc.possessive_adjectives "possessive-adjectives" "ru"
      "*This is my book. Her children are at school.* *My, your, his, her, its, our, their* стоят прямо перед существительным и не меняются, сколько бы его ни было: *her child*, *her children*. *His* или *her* выбирают по хозяину: *her brother* значит брат девушки."
      "Our house is small, but the kitchen is big." "Their car is new and already dirty.",
    expl ids.kc.possessive_adjectives "possessive-adjectives" "uz"
      "*This is my book. Her children are at school.* *My, your, his, her, its, our, their* otdan darhol oldin turadi va ot koʻplikda boʻlsa ham oʻzgarmaydi: *her child*, *her children*. Oʻzbekchada «uning» hammaga bitta, inglizchada esa egasi erkak boʻlsa *his*, ayol boʻlsa *her*: *her brother* qizning akasi."
      "Our house is small, but the kitchen is big." "Their car is new and already dirty.",

    expl ids.kc.possessive_s "possessive-s" "en"
      "*This is Amina's bag.* The owner plus *'s*, and everyone knows whose bag it is. Use it for people and animals: *my brother's phone*, *the cat's bowl*. When the owner is a thing, English usually takes *of*: *the door of the car*."
      "My brother's phone is new, and he reminds me every hour." "The children's room is upstairs.",
    expl ids.kc.possessive_s "possessive-s" "ru"
      "*This is Amina's bag.* Хозяин плюс *'s*, и сразу ясно, чья сумка. Так говорят о людях и животных: *my brother's phone*, *the cat's bowl*. Если хозяин вещь, обычно берут *of*: *the door of the car*."
      "My brother's phone is new, and he reminds me every hour." "The children's room is upstairs.",
    expl ids.kc.possessive_s "possessive-s" "uz"
      "*This is Amina's bag.* Egasi va *'s*, sumka kimniki ekani darhol aniq. Bu odamlar va hayvonlar uchun: *my brother's phone*, *the cat's bowl*. Egasi narsa boʻlsa, odatda *of* ishlatiladi: *the door of the car*."
      "My brother's phone is new, and he reminds me every hour." "The children's room is upstairs.",

    expl ids.kc.plural_regular "plural-regular" "en"
      "*One book, two books.* Usually *-s* is enough. After *s, x, ch, sh* add *-es*, or the word can't be said: *boxes, watches*. A consonant + *y* turns into *-ies*: *city, cities*."
      "three cats and one very tired dog" "five boxes of books",
    expl ids.kc.plural_regular "plural-regular" "ru"
      "*One book, two books.* Обычно хватает *-s*. После *s, x, ch, sh* добавляем *-es*, иначе слово не выговорить: *boxes, watches*. Согласная + *y* превращается в *-ies*: *city, cities*."
      "three cats and one very tired dog" "five boxes of books",
    expl ids.kc.plural_regular "plural-regular" "uz"
      "*One book, two books.* Odatda *-s* yetarli. *s, x, ch, sh* dan keyin *-es* qoʻshiladi, aks holda soʻzni aytib boʻlmaydi: *boxes, watches*. Undosh + *y* esa *-ies* ga aylanadi: *city, cities*."
      "three cats and one very tired dog" "five boxes of books",

    expl ids.kc.plural_irregular "plural-irregular" "en"
      "*One man, two men. One child, two children.* These words make their own plurals and never take *-s*. There aren't many of them, and they stick best learned in pairs: *foot, feet*; *person, people*."
      "My feet hurt after football." "Three people are waiting for you.",
    expl ids.kc.plural_irregular "plural-irregular" "ru"
      "*One man, two men. One child, two children.* Эти слова живут по своим правилам и *-s* не берут. Их немного, и запоминаются они лучше всего парами: *foot, feet*; *person, people*."
      "My feet hurt after football." "Three people are waiting for you.",
    expl ids.kc.plural_irregular "plural-irregular" "uz"
      "*One man, two men. One child, two children.* Bu soʻzlar koʻplikni oʻzicha yasaydi va *-s* olmaydi. Ular koʻp emas, juft holda yaxshiroq esda qoladi: *foot, feet*; *person, people*."
      "My feet hurt after football." "Three people are waiting for you.",

    expl ids.kc.demonstratives "demonstratives" "en"
      "*This book* is in your hands; *that house* is the one you see out of the window. *This* and *that* are for one thing, *these* and *those* for several. Near you: *this, these*. Further away: *that, those*."
      "These apples are sweet." "Is that your bike over there?",
    expl ids.kc.demonstratives "demonstratives" "ru"
      "*This book* у вас в руках, *that house* видно в окно. *This* и *that* про одну вещь, *these* и *those* про несколько. Рядом: *this, these*. Подальше: *that, those*."
      "These apples are sweet." "Is that your bike over there?",
    expl ids.kc.demonstratives "demonstratives" "uz"
      "*This book* qoʻlingizda, *that house* derazadan koʻrinib turibdi. *This* va *that* bitta narsa uchun, *these* va *those* bir nechta narsa uchun. Yaqinda: *this, these*. Uzoqroqda: *that, those*."
      "These apples are sweet." "Is that your bike over there?",

  ],
} | s.File
