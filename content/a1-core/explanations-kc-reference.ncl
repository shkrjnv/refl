# CEFR A1 core: short explanations for adjectives, adverbs, prepositions and quantifiers.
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
    expl ids.kc.adjective_position "adjective-position" "en"
      "A red car. The car is red. An adjective goes before a noun or after be; it does not take -s."
      "two small dogs" "The dogs are small.",
    expl ids.kc.adjective_position "adjective-position" "ru"
      "*A red car. The car is red.* Прилагательное стоит перед существительным или после be и не получает -s."
      "two small dogs" "The dogs are small.",
    expl ids.kc.adjective_position "adjective-position" "uz"
      "*A red car. The car is red.* Sifat ot oldida yoki be dan keyin turadi va -s olmaydi."
      "two small dogs" "The dogs are small.",

    expl ids.kc.adverb_frequency "adverb-frequency" "en"
      "I always drink tea. She is never late. Frequency adverbs go before the main verb and after be."
      "We often walk here." "He usually works at home.",
    expl ids.kc.adverb_frequency "adverb-frequency" "ru"
      "*I always drink tea. She is never late.* Наречие частоты стоит перед смысловым глаголом и после be."
      "We often walk here." "He usually works at home.",
    expl ids.kc.adverb_frequency "adverb-frequency" "uz"
      "*I always drink tea. She is never late.* Takrorlik ravishi asosiy feʼldan oldin va be dan keyin turadi."
      "We often walk here." "He usually works at home.",

    expl ids.kc.preposition_place "preposition-place" "en"
      "The keys are in the bag. The cup is on the table. I am at the door. In = inside, on = surface, at = point."
      "She is in the kitchen." "The book is on the desk.",
    expl ids.kc.preposition_place "preposition-place" "ru"
      "*The keys are in the bag. The cup is on the table. I am at the door.* In — внутри, on — на поверхности, at — у точки."
      "She is in the kitchen." "The book is on the desk.",
    expl ids.kc.preposition_place "preposition-place" "uz"
      "*The keys are in the bag. The cup is on the table. I am at the door.* In — ichida, on — ustida, at — bir nuqtada."
      "She is in the kitchen." "The book is on the desk.",

    expl ids.kc.preposition_time "preposition-time" "en"
      "In July, on Monday, at seven o'clock. Use in for months, years, seasons and parts of the day (in the morning); on for days and dates; at for clock times and at night."
      "We meet on Friday." "The film starts at 8.",
    expl ids.kc.preposition_time "preposition-time" "ru"
      "*In July, on Monday, at seven o'clock.* In — месяцы, годы, времена года и части дня (*in the morning*), on — дни и даты, at — время на часах и *at night*."
      "We meet on Friday." "The film starts at 8.",
    expl ids.kc.preposition_time "preposition-time" "uz"
      "*In July, on Monday, at seven o'clock.* In — oylar, yillar, fasllar va kun qismlari (*in the morning*), on — kunlar va sanalar, at — soat vaqti va *at night* uchun."
      "We meet on Friday." "The film starts at 8.",

    expl ids.kc.some_any "some-any" "en"
      "I have some apples. I don't have any milk. Do you have any questions? Some = positive sentences, offers and requests (Would you like some tea?); any = negatives and ordinary questions."
      "There is some bread." "She doesn't need any help.",
    expl ids.kc.some_any "some-any" "ru"
      "*I have some apples. I don't have any milk. Do you have any questions?* Some — в утверждениях, а также в предложениях-угощениях и просьбах (*Would you like some tea?*); any — в отрицаниях и обычных вопросах."
      "There is some bread." "She doesn't need any help.",
    expl ids.kc.some_any "some-any" "uz"
      "*I have some apples. I don't have any milk. Do you have any questions?* Some — tasdiq gaplarda hamda taklif va iltimoslarda (*Would you like some tea?*), any — inkor gaplarda va oddiy savollarda."
      "There is some bread." "She doesn't need any help.",

    expl ids.kc.much_many "much-many" "en"
      "How many books? How much water? Many goes with countable plurals, much with uncountable nouns."
      "I don't have much time." "There are many shops here.",
    expl ids.kc.much_many "much-many" "ru"
      "*How many books? How much water?* Many — с исчисляемыми во множественном числе, much — с неисчисляемыми."
      "I don't have much time." "There are many shops here.",
    expl ids.kc.much_many "much-many" "uz"
      "*How many books? How much water?* Many — sanaladigan koʻplik bilan, much — sanalmaydigan otlar bilan."
      "I don't have much time." "There are many shops here.",
  ],
} | s.File
