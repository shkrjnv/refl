# Bank: en.gram.noun.countability. Generated draft text, imported by
# tools/bank-import/bank_from_json.py; tasks are shown after review
# group `a1-practice-countability` is reviewed in ru and en.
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
        group = "practice-countability",
        family = "practice.countability.number.choice",
        n = 1,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "There are three ___ in the kitchen.",
        answer = "chairs",
        options = [{ text = "chair", misconception = "en.mis.noun.singular-after-number" }, { text = "a chairs", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "How many? After two, three and more the noun is plural.", ru = "Сколько? После *two, three* и дальше существительное во множественном числе.", uz = "Nechta? *Two, three* va undan keyin ot koʻplikda boʻladi." },
        why = { en = "After a number bigger than one the noun is plural, chairs: There are three chairs in the kitchen.", ru = "После числа больше одного нужно множественное число, *chairs*: *There are three chairs in the kitchen.*", uz = "Birdan katta sondan keyin koʻplik keladi, *chairs*: *There are three chairs in the kitchen.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-countability",
        family = "practice.countability.number.choice",
        n = 2,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "I have two ___ and a brother.",
        answer = "sisters",
        options = [{ text = "sister", misconception = "en.mis.noun.singular-after-number" }, { text = "a sisters", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "How many? After two, three and more the noun is plural.", ru = "Сколько? После *two, three* и дальше существительное во множественном числе.", uz = "Nechta? *Two, three* va undan keyin ot koʻplikda boʻladi." },
        why = { en = "After a number bigger than one the noun is plural, sisters: I have two sisters and a brother.", ru = "После числа больше одного нужно множественное число, *sisters*: *I have two sisters and a brother.*", uz = "Birdan katta sondan keyin koʻplik keladi, *sisters*: *I have two sisters and a brother.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-countability",
        family = "practice.countability.mass.choice",
        n = 1,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "Can I have ___, please? I'm thirsty.",
        answer = "some water",
        options = [{ text = "a water", misconception = "en.mis.noun.a-with-uncountable" }, { text = "some waters", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count water, so there is no a and no -s: Can I have some water, please?", ru = "*water* не считают, поэтому без *a* и без *-s*: *Can I have some water, please?*", uz = "*water* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *Can I have some water, please?*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-countability",
        family = "practice.countability.mass.choice",
        n = 2,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "We need ___ for the soup.",
        answer = "some salt",
        options = [{ text = "a salt", misconception = "en.mis.noun.a-with-uncountable" }, { text = "some salts", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count salt, so there is no a and no -s: We need some salt for the soup.", ru = "*salt* не считают, поэтому без *a* и без *-s*: *We need some salt for the soup.*", uz = "*salt* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *We need some salt for the soup.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-countability",
        family = "practice.countability.mass.choice",
        n = 3,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "My teacher gave me ___.",
        answer = "some good advice",
        options = [{ text = "a good advice", misconception = "en.mis.noun.a-with-uncountable" }, { text = "some good advices", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count advice, so there is no a and no -s: My teacher gave me some good advice.", ru = "*advice* не считают, поэтому без *a* и без *-s*: *My teacher gave me some good advice.*", uz = "*advice* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *My teacher gave me some good advice.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-countability",
        family = "practice.countability.mass.choice",
        n = 4,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "Aziz doesn't eat ___ in the evening.",
        answer = "bread",
        options = [{ text = "a bread", misconception = "en.mis.noun.a-with-uncountable" }, { text = "breads", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count bread, so there is no a and no -s: Aziz doesn't eat bread in the evening.", ru = "*bread* не считают, поэтому без *a* и без *-s*: *Aziz doesn't eat bread in the evening.*", uz = "*bread* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *Aziz doesn't eat bread in the evening.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-countability",
        family = "practice.countability.unit.choice",
        n = 1,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "I bought two ___ for dinner.",
        answer = "loaves of bread",
        options = [{ text = "breads", misconception = "en.mis.noun.plural-uncountable" }, { text = "loaf of bread", misconception = "en.mis.noun.singular-after-number" }],
        hint = { en = "What do we count here: the thing itself or its cups, slices, pieces?", ru = "Что здесь считают: само вещество или чашки, ломтики, куски?", uz = "Bu yerda nima sanaladi: narsaning oʻzimi yoki piyola, tilim, boʻlaklarmi?" },
        why = { en = "We count the cups, slices or pieces, so the -s goes there: I bought two loaves of bread for dinner.", ru = "Считают чашки, ломтики или куски, поэтому *-s* стоит там: *I bought two loaves of bread for dinner.*", uz = "Piyola, tilim yoki boʻlaklar sanaladi, shuning uchun *-s* oʻsha yerda: *I bought two loaves of bread for dinner.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-countability",
        family = "practice.countability.unit.choice",
        n = 2,
        kc = "en.gram.noun.countability",
        difficulty = 3,
        stimulus = "Put two ___ in the pan.",
        answer = "cups of rice",
        options = [{ text = "rices", misconception = "en.mis.noun.plural-uncountable" }, { text = "cup of rice", misconception = "en.mis.noun.singular-after-number" }],
        hint = { en = "What do we count here: the thing itself or its cups, slices, pieces?", ru = "Что здесь считают: само вещество или чашки, ломтики, куски?", uz = "Bu yerda nima sanaladi: narsaning oʻzimi yoki piyola, tilim, boʻlaklarmi?" },
        why = { en = "We count the cups, slices or pieces, so the -s goes there: Put two cups of rice in the pan.", ru = "Считают чашки, ломтики или куски, поэтому *-s* стоит там: *Put two cups of rice in the pan.*", uz = "Piyola, tilim yoki boʻlaklar sanaladi, shuning uchun *-s* oʻsha yerda: *Put two cups of rice in the pan.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-countability",
        family = "practice.countability.number.find",
        n = 1,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "My uncle has four horse and a dog.",
        answer = "horse",
        options = [{ text = "My uncle", misconception = "en.mis.noun.singular-after-number" }, { text = "a dog", misconception = "en.mis.noun.singular-after-number" }],
        hint = { en = "How many? After two, three and more the noun is plural.", ru = "Сколько? После *two, three* и дальше существительное во множественном числе.", uz = "Nechta? *Two, three* va undan keyin ot koʻplikda boʻladi." },
        why = { en = "After a number bigger than one the noun is plural, horses: My uncle has four horses and a dog.", ru = "После числа больше одного нужно множественное число, *horses*: *My uncle has four horses and a dog.*", uz = "Birdan katta sondan keyin koʻplik keladi, *horses*: *My uncle has four horses and a dog.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-countability",
        family = "practice.countability.mass.find",
        n = 1,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "I'd like an information about trains to Samarkand.",
        answer = "an information",
        options = [{ text = "I'd like", misconception = "en.mis.noun.a-with-uncountable" }, { text = "to Samarkand", misconception = "en.mis.noun.a-with-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count information, so there is no a and no -s: I'd like some information about trains to Samarkand.", ru = "*information* не считают, поэтому без *a* и без *-s*: *I'd like some information about trains to Samarkand.*", uz = "*information* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *I'd like some information about trains to Samarkand.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-countability",
        family = "practice.countability.mass.find",
        n = 2,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "We bought new furnitures for the living room.",
        answer = "furnitures",
        options = [{ text = "We bought", misconception = "en.mis.noun.plural-uncountable" }, { text = "the living room", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count furniture, so there is no a and no -s: We bought new furniture for the living room.", ru = "*furniture* не считают, поэтому без *a* и без *-s*: *We bought new furniture for the living room.*", uz = "*furniture* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *We bought new furniture for the living room.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-countability",
        family = "practice.countability.mass.find",
        n = 3,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "I don't have moneys for a taxi.",
        answer = "moneys",
        options = [{ text = "I don't have", misconception = "en.mis.noun.plural-uncountable" }, { text = "for a taxi", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count money, so there is no a and no -s: I don't have money for a taxi.", ru = "*money* не считают, поэтому без *a* и без *-s*: *I don't have money for a taxi.*", uz = "*money* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *I don't have money for a taxi.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.number.gap",
        n = 1,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "There are five ___ (book) on the desk.",
        answer = "books",
        accepted = ["books"],
        expected_wrong = [{ pattern = "book", misconception = "en.mis.noun.singular-after-number" }, { pattern = "a books", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "How many? After two, three and more the noun is plural.", ru = "Сколько? После *two, three* и дальше существительное во множественном числе.", uz = "Nechta? *Two, three* va undan keyin ot koʻplikda boʻladi." },
        why = { en = "After a number bigger than one the noun is plural, books: There are five books on the desk.", ru = "После числа больше одного нужно множественное число, *books*: *There are five books on the desk.*", uz = "Birdan katta sondan keyin koʻplik keladi, *books*: *There are five books on the desk.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.number.gap",
        n = 2,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "Our flat has three ___ (room).",
        answer = "rooms",
        accepted = ["rooms"],
        expected_wrong = [{ pattern = "room", misconception = "en.mis.noun.singular-after-number" }, { pattern = "a rooms", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "How many? After two, three and more the noun is plural.", ru = "Сколько? После *two, three* и дальше существительное во множественном числе.", uz = "Nechta? *Two, three* va undan keyin ot koʻplikda boʻladi." },
        why = { en = "After a number bigger than one the noun is plural, rooms: Our flat has three rooms.", ru = "После числа больше одного нужно множественное число, *rooms*: *Our flat has three rooms.*", uz = "Birdan katta sondan keyin koʻplik keladi, *rooms*: *Our flat has three rooms.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.number.gap",
        n = 3,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "Timur has two ___ (watch), an old one and a new one.",
        answer = "watches",
        accepted = ["watches"],
        expected_wrong = [{ pattern = "watch", misconception = "en.mis.noun.singular-after-number" }, { pattern = "a watches", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "How many? After two, three and more the noun is plural.", ru = "Сколько? После *two, three* и дальше существительное во множественном числе.", uz = "Nechta? *Two, three* va undan keyin ot koʻplikda boʻladi." },
        why = { en = "After a number bigger than one the noun is plural, watches: Timur has two watches, an old one and a new one.", ru = "После числа больше одного нужно множественное число, *watches*: *Timur has two watches, an old one and a new one.*", uz = "Birdan katta sondan keyin koʻplik keladi, *watches*: *Timur has two watches, an old one and a new one.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.number.gap",
        n = 4,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "I need ten ___ (egg) for this cake.",
        answer = "eggs",
        accepted = ["eggs"],
        expected_wrong = [{ pattern = "egg", misconception = "en.mis.noun.singular-after-number" }, { pattern = "an eggs", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "How many? After two, three and more the noun is plural.", ru = "Сколько? После *two, three* и дальше существительное во множественном числе.", uz = "Nechta? *Two, three* va undan keyin ot koʻplikda boʻladi." },
        why = { en = "After a number bigger than one the noun is plural, eggs: I need ten eggs for this cake.", ru = "После числа больше одного нужно множественное число, *eggs*: *I need ten eggs for this cake.*", uz = "Birdan katta sondan keyin koʻplik keladi, *eggs*: *I need ten eggs for this cake.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.mass.gap",
        n = 1,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "Do you take ___ (sugar) in your tea?",
        answer = "sugar",
        instruction = "instr.gap-fill-article",
        accepted = ["sugar"],
        expected_wrong = [{ pattern = "a sugar", misconception = "en.mis.noun.a-with-uncountable" }, { pattern = "sugars", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count sugar, so there is no a and no -s: Do you take sugar in your tea?", ru = "*sugar* не считают, поэтому без *a* и без *-s*: *Do you take sugar in your tea?*", uz = "*sugar* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *Do you take sugar in your tea?*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.mass.gap",
        n = 2,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "I usually have ___ (bread) and cheese for breakfast.",
        answer = "bread",
        instruction = "instr.gap-fill-article",
        accepted = ["bread"],
        expected_wrong = [{ pattern = "a bread", misconception = "en.mis.noun.a-with-uncountable" }, { pattern = "breads", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count bread, so there is no a and no -s: I usually have bread and cheese for breakfast.", ru = "*bread* не считают, поэтому без *a* и без *-s*: *I usually have bread and cheese for breakfast.*", uz = "*bread* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *I usually have bread and cheese for breakfast.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.mass.gap",
        n = 3,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "There is ___ (snow) on the mountains.",
        answer = "snow",
        instruction = "instr.gap-fill-article",
        accepted = ["snow"],
        expected_wrong = [{ pattern = "a snow", misconception = "en.mis.noun.a-with-uncountable" }, { pattern = "snows", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count snow, so there is no a and no -s: There is snow on the mountains.", ru = "*snow* не считают, поэтому без *a* и без *-s*: *There is snow on the mountains.*", uz = "*snow* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *There is snow on the mountains.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.mass.gap",
        n = 4,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "The car needs ___ (petrol).",
        answer = "petrol",
        instruction = "instr.gap-fill-article",
        accepted = ["petrol"],
        expected_wrong = [{ pattern = "a petrol", misconception = "en.mis.noun.a-with-uncountable" }, { pattern = "petrols", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count petrol, so there is no a and no -s: The car needs petrol.", ru = "*petrol* не считают, поэтому без *a* и без *-s*: *The car needs petrol.*", uz = "*petrol* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *The car needs petrol.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.mass.gap",
        n = 5,
        kc = "en.gram.noun.countability",
        difficulty = 3,
        stimulus = "You can't buy ___ (happiness).",
        answer = "happiness",
        instruction = "instr.gap-fill-article",
        accepted = ["happiness"],
        expected_wrong = [{ pattern = "a happiness", misconception = "en.mis.noun.a-with-uncountable" }, { pattern = "happinesses", misconception = "en.mis.noun.plural-uncountable" }],
        hint = { en = "Can you say one, two, three of it?", ru = "Можно посчитать это: один, два, три?", uz = "Buni sanab boʻladimi: bitta, ikkita, uchta?" },
        why = { en = "We don't count happiness, so there is no a and no -s: You can't buy happiness.", ru = "*happiness* не считают, поэтому без *a* и без *-s*: *You can't buy happiness.*", uz = "*happiness* sanalmaydi, shuning uchun *a* ham, *-s* ham yoʻq: *You can't buy happiness.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.unit.gap",
        n = 1,
        kc = "en.gram.noun.countability",
        difficulty = 1,
        stimulus = "Two ___ (cup) of coffee, please.",
        answer = "cups",
        accepted = ["cups"],
        expected_wrong = [{ pattern = "cup", misconception = "en.mis.noun.singular-after-number" }, { pattern = "a cups", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "What do we count here: the thing itself or its cups, slices, pieces?", ru = "Что здесь считают: само вещество или чашки, ломтики, куски?", uz = "Bu yerda nima sanaladi: narsaning oʻzimi yoki piyola, tilim, boʻlaklarmi?" },
        why = { en = "We count the cups, slices or pieces, so the -s goes there: Two cups of coffee, please.", ru = "Считают чашки, ломтики или куски, поэтому *-s* стоит там: *Two cups of coffee, please.*", uz = "Piyola, tilim yoki boʻlaklar sanaladi, shuning uchun *-s* oʻsha yerda: *Two cups of coffee, please.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.unit.gap",
        n = 2,
        kc = "en.gram.noun.countability",
        difficulty = 2,
        stimulus = "I ate three ___ (slice) of pizza.",
        answer = "slices",
        accepted = ["slices"],
        expected_wrong = [{ pattern = "slice", misconception = "en.mis.noun.singular-after-number" }, { pattern = "a slices", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "What do we count here: the thing itself or its cups, slices, pieces?", ru = "Что здесь считают: само вещество или чашки, ломтики, куски?", uz = "Bu yerda nima sanaladi: narsaning oʻzimi yoki piyola, tilim, boʻlaklarmi?" },
        why = { en = "We count the cups, slices or pieces, so the -s goes there: I ate three slices of pizza.", ru = "Считают чашки, ломтики или куски, поэтому *-s* стоит там: *I ate three slices of pizza.*", uz = "Piyola, tilim yoki boʻlaklar sanaladi, shuning uchun *-s* oʻsha yerda: *I ate three slices of pizza.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-countability",
        family = "practice.countability.unit.gap",
        n = 3,
        kc = "en.gram.noun.countability",
        difficulty = 3,
        stimulus = "She gave me two ___ (piece) of advice.",
        answer = "pieces",
        accepted = ["pieces"],
        expected_wrong = [{ pattern = "piece", misconception = "en.mis.noun.singular-after-number" }, { pattern = "a pieces", misconception = "en.mis.article.a-with-plural" }],
        hint = { en = "What do we count here: the thing itself or its cups, slices, pieces?", ru = "Что здесь считают: само вещество или чашки, ломтики, куски?", uz = "Bu yerda nima sanaladi: narsaning oʻzimi yoki piyola, tilim, boʻlaklarmi?" },
        why = { en = "We count the cups, slices or pieces, so the -s goes there: She gave me two pieces of advice.", ru = "Считают чашки, ломтики или куски, поэтому *-s* стоит там: *She gave me two pieces of advice.*", uz = "Piyola, tilim yoki boʻlaklar sanaladi, shuning uchun *-s* oʻsha yerda: *She gave me two pieces of advice.*" },
      },
  ],
}
