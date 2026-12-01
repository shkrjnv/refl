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
      "*A red car. The car is red.* An adjective goes before the noun or after *be*. It never changes: there can be ten cars, and *red* stays *red*, with no *-s*."
      "two small dogs" "The dogs are small and very loud.",
    expl ids.kc.adjective_position "adjective-position" "ru"
      "*A red car. The car is red.* Прилагательное стоит перед существительным или после *be*. И оно не меняется: машин может быть десять, а *red* так и остаётся *red*, без *-s*."
      "two small dogs" "The dogs are small and very loud.",
    expl ids.kc.adjective_position "adjective-position" "uz"
      "*A red car. The car is red.* Sifat otdan oldin yoki *be* dan keyin turadi. U oʻzgarmaydi: mashina oʻnta boʻlsa ham, *red* *-s* siz *red* boʻlib qoladi."
      "two small dogs" "The dogs are small and very loud.",

    expl ids.kc.adverb_frequency "adverb-frequency" "en"
      "*I always drink tea. She is never late.* *Always, usually, often, sometimes, never* go in front of an ordinary verb but after *am, is, are*. *Be* likes to go first; every other verb lets the adverb in ahead of it."
      "We often walk here after school." "He usually works at home in his pyjamas.",
    expl ids.kc.adverb_frequency "adverb-frequency" "ru"
      "*I always drink tea. She is never late.* *Always, usually, often, sometimes, never* встают перед обычным глаголом, но после *am, is, are*. *Be* любит идти первым, а все остальные глаголы пропускают наречие вперёд."
      "We often walk here after school." "He usually works at home in his pyjamas.",
    expl ids.kc.adverb_frequency "adverb-frequency" "uz"
      "*I always drink tea. She is never late.* *Always, usually, often, sometimes, never* oddiy feʼldan oldin, lekin *am, is, are* dan keyin turadi. *Be* birinchi turishni yaxshi koʻradi, qolgan feʼllar esa ravishni oldinga oʻtkazib yuboradi."
      "We often walk here after school." "He usually works at home in his pyjamas.",

    expl ids.kc.preposition_place "preposition-place" "en"
      "*The keys are in the bag*: inside. *The cup is on the table*: on top of a surface. *I am at the door*: at a point. If your keys are *on the bag*, they are lying on top of it."
      "She is in the kitchen." "The book is on the desk, under three other books.",
    expl ids.kc.preposition_place "preposition-place" "ru"
      "*The keys are in the bag*: внутри. *The cup is on the table*: на поверхности. *I am at the door*: у точки. Если ключи *on the bag*, значит, они лежат сверху на сумке."
      "She is in the kitchen." "The book is on the desk, under three other books.",
    expl ids.kc.preposition_place "preposition-place" "uz"
      "*The keys are in the bag*: ichida. *The cup is on the table*: ustida. *I am at the door*: bir nuqtada, yonida. Kalitlar *on the bag* boʻlsa, ular sumkaning ustida yotibdi."
      "She is in the kitchen." "The book is on the desk, under three other books.",

    expl ids.kc.preposition_time "preposition-time" "en"
      "*In July, on Monday, at seven.* The shorter the stretch of time, the more exact the preposition. *In* is for long ones: months, years, seasons, *in the morning*. *On* is for days and dates. *At* is for clock times, plus *at night*, which you just have to remember."
      "We meet on Friday." "The film starts at 8, so we leave at 7.",
    expl ids.kc.preposition_time "preposition-time" "ru"
      "*In July, on Monday, at seven.* Чем короче отрезок времени, тем точнее предлог. *In* для длинных: месяцы, годы, времена года, *in the morning*. *On* для дней и дат. *At* для времени на часах и для *at night*, которое придётся просто запомнить."
      "We meet on Friday." "The film starts at 8, so we leave at 7.",
    expl ids.kc.preposition_time "preposition-time" "uz"
      "*In July, on Monday, at seven.* Vaqt qanchalik qisqa boʻlsa, predlog shunchalik aniq. *In* uzun vaqtlar uchun: oylar, yillar, fasllar, *in the morning*. *On* kunlar va sanalar uchun. *At* soat vaqti uchun, yana *at night* uchun, uni shunchaki eslab qolish kerak."
      "We meet on Friday." "The film starts at 8, so we leave at 7.",

    expl ids.kc.some_any "some-any" "en"
      "*I have some apples. I don't have any milk.* *Some* lives in positive sentences, *any* in negatives and ordinary questions. When you offer or ask for something, *some* comes back: *Would you like some tea?* You offer tea with confidence."
      "There is some bread, but someone ate the cheese." "She doesn't need any help.",
    expl ids.kc.some_any "some-any" "ru"
      "*I have some apples. I don't have any milk.* *Some* живёт в утвердительных предложениях, *any* в отрицаниях и обычных вопросах. Когда вы что-то предлагаете или просите, возвращается *some*: *Would you like some tea?* Чаем угощают уверенно."
      "There is some bread, but someone ate the cheese." "She doesn't need any help.",
    expl ids.kc.some_any "some-any" "uz"
      "*I have some apples. I don't have any milk.* *Some* tasdiq gaplarda, *any* inkor gaplarda va oddiy savollarda keladi. Biror narsa taklif qilganda yoki soʻraganda yana *some* qaytadi: *Would you like some tea?* Choyni ishonch bilan taklif qilishadi."
      "There is some bread, but someone ate the cheese." "She doesn't need any help.",

    expl ids.kc.much_many "much-many" "en"
      "*How many books? How much water?* You can count books, so *many*. You can count glasses of water, but not water itself, so *much*. *Many* goes with plurals, *much* with things you can't count."
      "I don't have much time." "There are many shops here and not one sells what I need.",
    expl ids.kc.much_many "much-many" "ru"
      "*How many books? How much water?* Книги можно пересчитать, поэтому *many*. Стаканы воды посчитать можно, а саму воду нет, поэтому *much*. *Many* идёт с множественным числом, *much* с тем, что не считается."
      "I don't have much time." "There are many shops here and not one sells what I need.",
    expl ids.kc.much_many "much-many" "uz"
      "*How many books? How much water?* Kitoblarni sanash mumkin, shuning uchun *many*. Suvni stakanlab sanash mumkin, suvning oʻzini emas, shuning uchun *much*. *Many* koʻplik bilan, *much* sanalmaydigan narsalar bilan keladi."
      "I don't have much time." "There are many shops here and not one sells what I need.",

  ],
} | s.File
