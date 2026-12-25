# Bank: en.gram.article.zero-general. Generated draft text, imported by
# tools/bank-import/bank_from_json.py; tasks are shown after review
# group `a1-practice-zero-general` is reviewed in ru and en.
let b = import "../lib/build.ncl" in
let micro = fun mis name lang_code text =>
  {
    id = "expl.a1.mis.%{name}.short.%{lang_code}",
    target = { kind = "misconception", id = mis },
    depth = "short",
    lang = lang_code,
    body = text,
    review = { status = "draft" },
  }
in
{
  misconceptions = [],
  explanations = [],
  items = [
    b.bank_task
      "choice"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.all.choice",
        n = 1,
        kc = "en.gram.article.zero-general",
        difficulty = 1,
        stimulus = "My little brother is afraid of ___.",
        answer = "dogs",
        options = [{ text = "the dogs", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "a dogs", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "Is it about these ones here, or about all of them?", ru = "Речь об этих, вот здесь, или обо всех вообще?", uz = "Gap aynan shular haqidami yoki umuman hammasi haqidami?" },
        why = { en = "This is about all of them, so no article: My little brother is afraid of dogs.", ru = "Речь обо всех вообще, поэтому без артикля: *My little brother is afraid of dogs.*", uz = "Gap umuman hammasi haqida, shuning uchun artikl yoʻq: *My little brother is afraid of dogs.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.all.choice",
        n = 2,
        kc = "en.gram.article.zero-general",
        difficulty = 1,
        stimulus = "___ have four legs.",
        answer = "Horses",
        options = [{ text = "The horses", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "A horses", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "Is it about these ones here, or about all of them?", ru = "Речь об этих, вот здесь, или обо всех вообще?", uz = "Gap aynan shular haqidami yoki umuman hammasi haqidami?" },
        why = { en = "This is about all of them, so no article: Horses have four legs.", ru = "Речь обо всех вообще, поэтому без артикля: *Horses have four legs.*", uz = "Gap umuman hammasi haqida, shuning uchun artikl yoʻq: *Horses have four legs.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.all.choice",
        n = 3,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "My aunt collects ___ from all over the world.",
        answer = "stamps",
        options = [{ text = "the stamps", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "a stamps", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "Is it about these ones here, or about all of them?", ru = "Речь об этих, вот здесь, или обо всех вообще?", uz = "Gap aynan shular haqidami yoki umuman hammasi haqidami?" },
        why = { en = "This is about all of them, so no article: My aunt collects stamps from all over the world.", ru = "Речь обо всех вообще, поэтому без артикля: *My aunt collects stamps from all over the world.*", uz = "Gap umuman hammasi haqida, shuning uchun artikl yoʻq: *My aunt collects stamps from all over the world.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.mass.choice",
        n = 1,
        kc = "en.gram.article.zero-general",
        difficulty = 1,
        stimulus = "___ is good for you. Eat some every day.",
        answer = "Fruit",
        options = [{ text = "The fruit", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "A fruit", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Is it this one here, or the thing in general?", ru = "Речь о том, что вот здесь, или о нём вообще?", uz = "Gap aynan shu yerdagisi haqidami yoki umumanmi?" },
        why = { en = "This is about fruit in general, and we don't count it, so no article: Fruit is good for you.", ru = "Речь о *fruit* вообще, и это не считают, поэтому без артикля: *Fruit is good for you.*", uz = "Gap umuman *fruit* haqida, u sanalmaydi, shuning uchun artikl yoʻq: *Fruit is good for you.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.mass.choice",
        n = 2,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "My father never drinks ___.",
        answer = "coffee",
        options = [{ text = "the coffee", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "a coffee", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Is it this one here, or the thing in general?", ru = "Речь о том, что вот здесь, или о нём вообще?", uz = "Gap aynan shu yerdagisi haqidami yoki umumanmi?" },
        why = { en = "This is about coffee in general, and we don't count it, so no article: My father never drinks coffee.", ru = "Речь о *coffee* вообще, и это не считают, поэтому без артикля: *My father never drinks coffee.*", uz = "Gap umuman *coffee* haqida, u sanalmaydi, shuning uchun artikl yoʻq: *My father never drinks coffee.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.idea.choice",
        n = 1,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "What was your best subject at school? — I was good at ___.",
        answer = "history",
        options = [{ text = "the history", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "a history", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Can you count it or point at it? Is it one special case?", ru = "Это можно посчитать или показать? Это особый случай?", uz = "Buni sanash yoki koʻrsatish mumkinmi? Bu alohida holatmi?" },
        why = { en = "An idea, a sport or a subject in general takes no article: I was good at history.", ru = "Понятие, спорт или предмет вообще стоят без артикля: *I was good at history.*", uz = "Tushuncha, sport yoki fan umuman aytilsa, artikl qoʻyilmaydi: *I was good at history.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.idea.choice",
        n = 2,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "___ is short. Do what you love.",
        answer = "Life",
        options = [{ text = "The life", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "A life", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Can you count it or point at it? Is it one special case?", ru = "Это можно посчитать или показать? Это особый случай?", uz = "Buni sanash yoki koʻrsatish mumkinmi? Bu alohida holatmi?" },
        why = { en = "An idea, a sport or a subject in general takes no article: Life is short.", ru = "Понятие, спорт или предмет вообще стоят без артикля: *Life is short.*", uz = "Tushuncha, sport yoki fan umuman aytilsa, artikl qoʻyilmaydi: *Life is short.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.idea.choice",
        n = 3,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "What is more important for you, ___ or free time?",
        answer = "money",
        options = [{ text = "the money", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "a money", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Can you count it or point at it? Is it one special case?", ru = "Это можно посчитать или показать? Это особый случай?", uz = "Buni sanash yoki koʻrsatish mumkinmi? Bu alohida holatmi?" },
        why = { en = "An idea, a sport or a subject in general takes no article: What is more important for you, money or free time?", ru = "Понятие, спорт или предмет вообще стоят без артикля: *What is more important for you, money or free time?*", uz = "Tushuncha, sport yoki fan umuman aytilsa, artikl qoʻyilmaydi: *What is more important for you, money or free time?*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.all.find",
        n = 1,
        kc = "en.gram.article.zero-general",
        difficulty = 1,
        stimulus = "The cats don't like water, but our cat loves it.",
        answer = "The cats",
        options = [{ text = "like water", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "our cat", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }],
        hint = { en = "Is it about these ones here, or about all of them?", ru = "Речь об этих, вот здесь, или обо всех вообще?", uz = "Gap aynan shular haqidami yoki umuman hammasi haqidami?" },
        why = { en = "This is about all of them, so no article: Cats don't like water, but our cat loves it.", ru = "Речь обо всех вообще, поэтому без артикля: *Cats don't like water, but our cat loves it.*", uz = "Gap umuman hammasi haqida, shuning uchun artikl yoʻq: *Cats don't like water, but our cat loves it.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.all.find",
        n = 2,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "I like a cars, and my brother likes motorbikes.",
        answer = "a cars",
        options = [{ text = "my brother", misconception = "en.mis.article.a-with-plural" }, { text = "motorbikes", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "Is it about these ones here, or about all of them?", ru = "Речь об этих, вот здесь, или обо всех вообще?", uz = "Gap aynan shular haqidami yoki umuman hammasi haqidami?" },
        why = { en = "This is about all of them, so no article: I like cars, and my brother likes motorbikes.", ru = "Речь обо всех вообще, поэтому без артикля: *I like cars, and my brother likes motorbikes.*", uz = "Gap umuman hammasi haqida, shuning uchun artikl yoʻq: *I like cars, and my brother likes motorbikes.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.mass.find",
        n = 1,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "My sister doesn't eat the meat, only vegetables and fruit.",
        answer = "the meat",
        options = [{ text = "My sister", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "only vegetables", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }],
        hint = { en = "Is it this one here, or the thing in general?", ru = "Речь о том, что вот здесь, или о нём вообще?", uz = "Gap aynan shu yerdagisi haqidami yoki umumanmi?" },
        why = { en = "This is about meat in general, and we don't count it, so no article: My sister doesn't eat meat, only vegetables and fruit.", ru = "Речь о *meat* вообще, и это не считают, поэтому без артикля: *My sister doesn't eat meat, only vegetables and fruit.*", uz = "Gap umuman *meat* haqida, u sanalmaydi, shuning uchun artikl yoʻq: *My sister doesn't eat meat, only vegetables and fruit.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.idea.find",
        n = 1,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "The love is more important than money.",
        answer = "The love",
        options = [{ text = "more important", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { text = "than money", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }],
        hint = { en = "Can you count it or point at it? Is it one special case?", ru = "Это можно посчитать или показать? Это особый случай?", uz = "Buni sanash yoki koʻrsatish mumkinmi? Bu alohida holatmi?" },
        why = { en = "An idea, a sport or a subject in general takes no article: Love is more important than money.", ru = "Понятие, спорт или предмет вообще стоят без артикля: *Love is more important than money.*", uz = "Tushuncha, sport yoki fan umuman aytilsa, artikl qoʻyilmaydi: *Love is more important than money.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.all.gap",
        n = 1,
        kc = "en.gram.article.zero-general",
        difficulty = 1,
        stimulus = "___ (apples) grow on trees.",
        answer = "Apples",
        instruction = "instr.gap-fill-article",
        accepted = ["Apples"],
        expected_wrong = [{ pattern = "The apples", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "An apples", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "Is it about these ones here, or about all of them?", ru = "Речь об этих, вот здесь, или обо всех вообще?", uz = "Gap aynan shular haqidami yoki umuman hammasi haqidami?" },
        why = { en = "This is about all of them, so no article: Apples grow on trees.", ru = "Речь обо всех вообще, поэтому без артикля: *Apples grow on trees.*", uz = "Gap umuman hammasi haqida, shuning uchun artikl yoʻq: *Apples grow on trees.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.all.gap",
        n = 2,
        kc = "en.gram.article.zero-general",
        difficulty = 1,
        stimulus = "Many children are afraid of ___ (spiders).",
        answer = "spiders",
        instruction = "instr.gap-fill-article",
        accepted = ["spiders"],
        expected_wrong = [{ pattern = "the spiders", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "a spiders", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "Is it about these ones here, or about all of them?", ru = "Речь об этих, вот здесь, или обо всех вообще?", uz = "Gap aynan shular haqidami yoki umuman hammasi haqidami?" },
        why = { en = "This is about all of them, so no article: Many children are afraid of spiders.", ru = "Речь обо всех вообще, поэтому без артикля: *Many children are afraid of spiders.*", uz = "Gap umuman hammasi haqida, shuning uchun artikl yoʻq: *Many children are afraid of spiders.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.all.gap",
        n = 3,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "My grandmother grows ___ (roses).",
        answer = "roses",
        instruction = "instr.gap-fill-article",
        accepted = ["roses"],
        expected_wrong = [{ pattern = "the roses", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "a roses", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "Is it about these ones here, or about all of them?", ru = "Речь об этих, вот здесь, или обо всех вообще?", uz = "Gap aynan shular haqidami yoki umuman hammasi haqidami?" },
        why = { en = "This is about all of them, so no article: My grandmother grows roses.", ru = "Речь обо всех вообще, поэтому без артикля: *My grandmother grows roses.*", uz = "Gap umuman hammasi haqida, shuning uchun artikl yoʻq: *My grandmother grows roses.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.all.gap",
        n = 4,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "___ (doctors) work long hours in every country.",
        answer = "Doctors",
        instruction = "instr.gap-fill-article",
        accepted = ["Doctors"],
        expected_wrong = [{ pattern = "The doctors", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "A doctors", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "Is it about these ones here, or about all of them?", ru = "Речь об этих, вот здесь, или обо всех вообще?", uz = "Gap aynan shular haqidami yoki umuman hammasi haqidami?" },
        why = { en = "This is about all of them, so no article: Doctors work long hours in every country.", ru = "Речь обо всех вообще, поэтому без артикля: *Doctors work long hours in every country.*", uz = "Gap umuman hammasi haqida, shuning uchun artikl yoʻq: *Doctors work long hours in every country.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.mass.gap",
        n = 1,
        kc = "en.gram.article.zero-general",
        difficulty = 1,
        stimulus = "We can't live without ___ (water).",
        answer = "water",
        instruction = "instr.gap-fill-article",
        accepted = ["water"],
        expected_wrong = [{ pattern = "the water", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "a water", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Is it this one here, or the thing in general?", ru = "Речь о том, что вот здесь, или о нём вообще?", uz = "Gap aynan shu yerdagisi haqidami yoki umumanmi?" },
        why = { en = "This is about water in general, and we don't count it, so no article: We can't live without water.", ru = "Речь о *water* вообще, и это не считают, поэтому без артикля: *We can't live without water.*", uz = "Gap umuman *water* haqida, u sanalmaydi, shuning uchun artikl yoʻq: *We can't live without water.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.mass.gap",
        n = 2,
        kc = "en.gram.article.zero-general",
        difficulty = 1,
        stimulus = "Is ___ (rice) cheaper than meat?",
        answer = "rice",
        instruction = "instr.gap-fill-article",
        accepted = ["rice"],
        expected_wrong = [{ pattern = "the rice", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "a rice", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Is it this one here, or the thing in general?", ru = "Речь о том, что вот здесь, или о нём вообще?", uz = "Gap aynan shu yerdagisi haqidami yoki umumanmi?" },
        why = { en = "This is about rice in general, and we don't count it, so no article: Is rice cheaper than meat?", ru = "Речь о *rice* вообще, и это не считают, поэтому без артикля: *Is rice cheaper than meat?*", uz = "Gap umuman *rice* haqida, u sanalmaydi, shuning uchun artikl yoʻq: *Is rice cheaper than meat?*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.mass.gap",
        n = 3,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "I love ___ (music). I listen to it every day.",
        answer = "music",
        instruction = "instr.gap-fill-article",
        accepted = ["music"],
        expected_wrong = [{ pattern = "the music", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "a music", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Is it this one here, or the thing in general?", ru = "Речь о том, что вот здесь, или о нём вообще?", uz = "Gap aynan shu yerdagisi haqidami yoki umumanmi?" },
        why = { en = "This is about music in general, and we don't count it, so no article: I love music.", ru = "Речь о *music* вообще, и это не считают, поэтому без артикля: *I love music.*", uz = "Gap umuman *music* haqida, u sanalmaydi, shuning uchun artikl yoʻq: *I love music.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.mass.gap",
        n = 4,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "___ (cheese) is made from milk.",
        answer = "Cheese",
        instruction = "instr.gap-fill-article",
        accepted = ["Cheese"],
        expected_wrong = [{ pattern = "The cheese", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "A cheese", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Is it this one here, or the thing in general?", ru = "Речь о том, что вот здесь, или о нём вообще?", uz = "Gap aynan shu yerdagisi haqidami yoki umumanmi?" },
        why = { en = "This is about cheese in general, and we don't count it, so no article: Cheese is made from milk.", ru = "Речь о *cheese* вообще, и это не считают, поэтому без артикля: *Cheese is made from milk.*", uz = "Gap umuman *cheese* haqida, u sanalmaydi, shuning uchun artikl yoʻq: *Cheese is made from milk.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.idea.gap",
        n = 1,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "___ (life) in a village is quieter than in a city.",
        answer = "Life",
        instruction = "instr.gap-fill-article",
        accepted = ["Life"],
        expected_wrong = [{ pattern = "The life", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "A life", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Can you count it or point at it? Is it one special case?", ru = "Это можно посчитать или показать? Это особый случай?", uz = "Buni sanash yoki koʻrsatish mumkinmi? Bu alohida holatmi?" },
        why = { en = "An idea, a sport or a subject in general takes no article: Life in a village is quieter than in a city.", ru = "Понятие, спорт или предмет вообще стоят без артикля: *Life in a village is quieter than in a city.*", uz = "Tushuncha, sport yoki fan umuman aytilsa, artikl qoʻyilmaydi: *Life in a village is quieter than in a city.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.idea.gap",
        n = 2,
        kc = "en.gram.article.zero-general",
        difficulty = 2,
        stimulus = "Young people need ___ (sleep).",
        answer = "sleep",
        instruction = "instr.gap-fill-article",
        accepted = ["sleep"],
        expected_wrong = [{ pattern = "the sleep", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "a sleep", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Can you count it or point at it? Is it one special case?", ru = "Это можно посчитать или показать? Это особый случай?", uz = "Buni sanash yoki koʻrsatish mumkinmi? Bu alohida holatmi?" },
        why = { en = "An idea, a sport or a subject in general takes no article: Young people need sleep.", ru = "Понятие, спорт или предмет вообще стоят без артикля: *Young people need sleep.*", uz = "Tushuncha, sport yoki fan umuman aytilsa, artikl qoʻyilmaydi: *Young people need sleep.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.idea.gap",
        n = 3,
        kc = "en.gram.article.zero-general",
        difficulty = 3,
        stimulus = "___ (football) is the most popular sport in Brazil.",
        answer = "Football",
        instruction = "instr.gap-fill-article",
        accepted = ["Football"],
        expected_wrong = [{ pattern = "The football", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "A football", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Can you count it or point at it? Is it one special case?", ru = "Это можно посчитать или показать? Это особый случай?", uz = "Buni sanash yoki koʻrsatish mumkinmi? Bu alohida holatmi?" },
        why = { en = "An idea, a sport or a subject in general takes no article: Football is the most popular sport in Brazil.", ru = "Понятие, спорт или предмет вообще стоят без артикля: *Football is the most popular sport in Brazil.*", uz = "Tushuncha, sport yoki fan umuman aytilsa, artikl qoʻyilmaydi: *Football is the most popular sport in Brazil.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-zero-general",
        family = "practice.zero-general.idea.gap",
        n = 4,
        kc = "en.gram.article.zero-general",
        difficulty = 3,
        stimulus = "She studies ___ (chemistry) at university.",
        answer = "chemistry",
        instruction = "instr.gap-fill-article",
        accepted = ["chemistry"],
        expected_wrong = [{ pattern = "the chemistry", misconception = "en.mis.article.the-for-general", confuses_with = "en.gram.article.second-mention" }, { pattern = "a chemistry", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Can you count it or point at it? Is it one special case?", ru = "Это можно посчитать или показать? Это особый случай?", uz = "Buni sanash yoki koʻrsatish mumkinmi? Bu alohida holatmi?" },
        why = { en = "An idea, a sport or a subject in general takes no article: She studies chemistry at university.", ru = "Понятие, спорт или предмет вообще стоят без артикля: *She studies chemistry at university.*", uz = "Tushuncha, sport yoki fan umuman aytilsa, artikl qoʻyilmaydi: *She studies chemistry at university.*" },
      },
  ],
}
