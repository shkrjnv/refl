# Bank: en.gram.article.a-an-sound. Generated draft text, imported by
# tools/bank-import/bank_from_json.py; tasks are shown after review
# group `a1-practice-a-an-sound` is reviewed in ru and en.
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
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.sound.choice",
        n = 1,
        kc = "en.gram.article.a-an-sound",
        difficulty = 1,
        stimulus = "I have ___ umbrella in my bag.",
        answer = "an",
        options = [{ text = "a", misconception = "en.mis.article.a-always" }, { text = "—", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Say the next word aloud. Does it begin with a vowel sound?", ru = "Скажите следующее слово вслух. Оно начинается с гласного звука?", uz = "Keyingi soʻzni ovoz chiqarib ayting. U unli tovush bilan boshlanadimi?" },
        why = { en = "An goes before a vowel sound, a before a consonant sound: I have an umbrella in my bag.", ru = "*An* — перед гласным звуком, *a* — перед согласным: *I have an umbrella in my bag.*", uz = "*An* unli tovushdan oldin, *a* undoshdan oldin keladi: *I have an umbrella in my bag.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.sound.choice",
        n = 2,
        kc = "en.gram.article.a-an-sound",
        difficulty = 1,
        stimulus = "She works in ___ office in the centre.",
        answer = "an",
        options = [{ text = "a", misconception = "en.mis.article.a-always" }, { text = "—", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Say the next word aloud. Does it begin with a vowel sound?", ru = "Скажите следующее слово вслух. Оно начинается с гласного звука?", uz = "Keyingi soʻzni ovoz chiqarib ayting. U unli tovush bilan boshlanadimi?" },
        why = { en = "An goes before a vowel sound, a before a consonant sound: She works in an office in the centre.", ru = "*An* — перед гласным звуком, *a* — перед согласным: *She works in an office in the centre.*", uz = "*An* unli tovushdan oldin, *a* undoshdan oldin keladi: *She works in an office in the centre.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.sound.choice",
        n = 3,
        kc = "en.gram.article.a-an-sound",
        difficulty = 1,
        stimulus = "There's ___ dog in front of our house.",
        answer = "a",
        options = [{ text = "an", misconception = "en.mis.article.an-by-letter" }, { text = "—", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Say the next word aloud. Does it begin with a vowel sound?", ru = "Скажите следующее слово вслух. Оно начинается с гласного звука?", uz = "Keyingi soʻzni ovoz chiqarib ayting. U unli tovush bilan boshlanadimi?" },
        why = { en = "An goes before a vowel sound, a before a consonant sound: There's a dog in front of our house.", ru = "*An* — перед гласным звуком, *a* — перед согласным: *There's a dog in front of our house.*", uz = "*An* unli tovushdan oldin, *a* undoshdan oldin keladi: *There's a dog in front of our house.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.tricky.choice",
        n = 1,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "I waited for ___ hour, but nobody came.",
        answer = "an",
        options = [{ text = "a", misconception = "en.mis.article.an-by-letter" }, { text = "—", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Listen to the first sound, don't look at the letter.", ru = "Слушайте первый звук, а не смотрите на букву.", uz = "Harfga qaramang, birinchi tovushni eshiting." },
        why = { en = "The first sound decides, not the letter: I waited for an hour, but nobody came.", ru = "Решает первый звук, а не буква: *I waited for an hour, but nobody came.*", uz = "Harf emas, birinchi tovush hal qiladi: *I waited for an hour, but nobody came.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.tricky.choice",
        n = 2,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "My sister studies at ___ university in Tashkent.",
        answer = "a",
        options = [{ text = "an", misconception = "en.mis.article.an-by-letter" }, { text = "—", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Listen to the first sound, don't look at the letter.", ru = "Слушайте первый звук, а не смотрите на букву.", uz = "Harfga qaramang, birinchi tovushni eshiting." },
        why = { en = "The first sound decides, not the letter: My sister studies at a university in Tashkent.", ru = "Решает первый звук, а не буква: *My sister studies at a university in Tashkent.*", uz = "Harf emas, birinchi tovush hal qiladi: *My sister studies at a university in Tashkent.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.tricky.choice",
        n = 3,
        kc = "en.gram.article.a-an-sound",
        difficulty = 3,
        stimulus = "It's ___ useful app. I use it every day.",
        answer = "a",
        options = [{ text = "an", misconception = "en.mis.article.an-by-letter" }, { text = "—", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Listen to the first sound, don't look at the letter.", ru = "Слушайте первый звук, а не смотрите на букву.", uz = "Harfga qaramang, birinchi tovushni eshiting." },
        why = { en = "The first sound decides, not the letter: It's a useful app.", ru = "Решает первый звук, а не буква: *It's a useful app.*", uz = "Harf emas, birinchi tovush hal qiladi: *It's a useful app.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.next.choice",
        n = 1,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "We live in ___ old house.",
        answer = "an",
        options = [{ text = "a", misconception = "en.mis.article.a-always" }, { text = "—", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Which word comes right after the article?", ru = "Какое слово стоит сразу после артикля?", uz = "Artikldan keyin qaysi soʻz turibdi?" },
        why = { en = "The article looks at the very next word, here the adjective: We live in an old house.", ru = "Артикль смотрит на ближайшее слово, здесь это прилагательное: *We live in an old house.*", uz = "Artikl eng yaqin soʻzga qaraydi, bu yerda u sifat: *We live in an old house.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.next.choice",
        n = 2,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "He bought ___ new umbrella.",
        answer = "a",
        options = [{ text = "an", misconception = "en.mis.article.an-by-letter" }, { text = "—", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Which word comes right after the article?", ru = "Какое слово стоит сразу после артикля?", uz = "Artikldan keyin qaysi soʻz turibdi?" },
        why = { en = "The article looks at the very next word, here the adjective: He bought a new umbrella.", ru = "Артикль смотрит на ближайшее слово, здесь это прилагательное: *He bought a new umbrella.*", uz = "Artikl eng yaqin soʻzga qaraydi, bu yerda u sifat: *He bought a new umbrella.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.sound.find",
        n = 1,
        kc = "en.gram.article.a-an-sound",
        difficulty = 1,
        stimulus = "My cousin is a engineer at the airport.",
        answer = "a engineer",
        options = [{ text = "My cousin", misconception = "en.mis.article.a-always" }, { text = "the airport", misconception = "en.mis.article.a-always" }],
        hint = { en = "Say the next word aloud. Does it begin with a vowel sound?", ru = "Скажите следующее слово вслух. Оно начинается с гласного звука?", uz = "Keyingi soʻzni ovoz chiqarib ayting. U unli tovush bilan boshlanadimi?" },
        why = { en = "An goes before a vowel sound, a before a consonant sound: My cousin is an engineer at the airport.", ru = "*An* — перед гласным звуком, *a* — перед согласным: *My cousin is an engineer at the airport.*", uz = "*An* unli tovushdan oldin, *a* undoshdan oldin keladi: *My cousin is an engineer at the airport.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.tricky.find",
        n = 1,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "You must wear an uniform in this hotel.",
        answer = "an uniform",
        options = [{ text = "You must", misconception = "en.mis.article.an-by-letter" }, { text = "this hotel", misconception = "en.mis.article.an-by-letter" }],
        hint = { en = "Listen to the first sound, don't look at the letter.", ru = "Слушайте первый звук, а не смотрите на букву.", uz = "Harfga qaramang, birinchi tovushni eshiting." },
        why = { en = "The first sound decides, not the letter: You must wear a uniform in this hotel.", ru = "Решает первый звук, а не буква: *You must wear a uniform in this hotel.*", uz = "Harf emas, birinchi tovush hal qiladi: *You must wear a uniform in this hotel.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.tricky.find",
        n = 2,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "Let's meet in a hour at the station.",
        answer = "a hour",
        options = [{ text = "Let's meet", misconception = "en.mis.article.an-by-letter" }, { text = "the station", misconception = "en.mis.article.an-by-letter" }],
        hint = { en = "Listen to the first sound, don't look at the letter.", ru = "Слушайте первый звук, а не смотрите на букву.", uz = "Harfga qaramang, birinchi tovushni eshiting." },
        why = { en = "The first sound decides, not the letter: Let's meet in an hour at the station.", ru = "Решает первый звук, а не буква: *Let's meet in an hour at the station.*", uz = "Harf emas, birinchi tovush hal qiladi: *Let's meet in an hour at the station.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.next.find",
        n = 1,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "It was a easy question, and everybody answered it.",
        answer = "a easy question",
        options = [{ text = "everybody", misconception = "en.mis.article.a-always" }, { text = "answered", misconception = "en.mis.article.a-always" }],
        hint = { en = "Which word comes right after the article?", ru = "Какое слово стоит сразу после артикля?", uz = "Artikldan keyin qaysi soʻz turibdi?" },
        why = { en = "The article looks at the very next word, here the adjective: It was an easy question, and everybody answered it.", ru = "Артикль смотрит на ближайшее слово, здесь это прилагательное: *It was an easy question, and everybody answered it.*", uz = "Artikl eng yaqin soʻzga qaraydi, bu yerda u sifat: *It was an easy question, and everybody answered it.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.sound.gap",
        n = 1,
        kc = "en.gram.article.a-an-sound",
        difficulty = 1,
        stimulus = "Would you like ___ (apple)?",
        answer = "an apple",
        instruction = "instr.gap-fill-article",
        accepted = ["an apple"],
        expected_wrong = [{ pattern = "a apple", misconception = "en.mis.article.a-always" }, { pattern = "apple", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Say the next word aloud. Does it begin with a vowel sound?", ru = "Скажите следующее слово вслух. Оно начинается с гласного звука?", uz = "Keyingi soʻzni ovoz chiqarib ayting. U unli tovush bilan boshlanadimi?" },
        why = { en = "An goes before a vowel sound, a before a consonant sound: Would you like an apple?", ru = "*An* — перед гласным звуком, *a* — перед согласным: *Would you like an apple?*", uz = "*An* unli tovushdan oldin, *a* undoshdan oldin keladi: *Would you like an apple?*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.sound.gap",
        n = 2,
        kc = "en.gram.article.a-an-sound",
        difficulty = 1,
        stimulus = "There's only one thing in the bowl: ___ (orange).",
        answer = "an orange",
        instruction = "instr.gap-fill-article",
        accepted = ["an orange"],
        expected_wrong = [{ pattern = "a orange", misconception = "en.mis.article.a-always" }, { pattern = "orange", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Say the next word aloud. Does it begin with a vowel sound?", ru = "Скажите следующее слово вслух. Оно начинается с гласного звука?", uz = "Keyingi soʻzni ovoz chiqarib ayting. U unli tovush bilan boshlanadimi?" },
        why = { en = "An goes before a vowel sound, a before a consonant sound: There's only one thing in the bowl: an orange.", ru = "*An* — перед гласным звуком, *a* — перед согласным: *There's only one thing in the bowl: an orange.*", uz = "*An* unli tovushdan oldin, *a* undoshdan oldin keladi: *There's only one thing in the bowl: an orange.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.sound.gap",
        n = 3,
        kc = "en.gram.article.a-an-sound",
        difficulty = 1,
        stimulus = "Does your town have ___ (airport)?",
        answer = "an airport",
        instruction = "instr.gap-fill-article",
        accepted = ["an airport"],
        expected_wrong = [{ pattern = "a airport", misconception = "en.mis.article.a-always" }, { pattern = "airport", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Say the next word aloud. Does it begin with a vowel sound?", ru = "Скажите следующее слово вслух. Оно начинается с гласного звука?", uz = "Keyingi soʻzni ovoz chiqarib ayting. U unli tovush bilan boshlanadimi?" },
        why = { en = "An goes before a vowel sound, a before a consonant sound: Does your town have an airport?", ru = "*An* — перед гласным звуком, *a* — перед согласным: *Does your town have an airport?*", uz = "*An* unli tovushdan oldin, *a* undoshdan oldin keladi: *Does your town have an airport?*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.sound.gap",
        n = 4,
        kc = "en.gram.article.a-an-sound",
        difficulty = 1,
        stimulus = "Timur has ___ (bike), but he never rides it.",
        answer = "a bike",
        instruction = "instr.gap-fill-article",
        accepted = ["a bike"],
        expected_wrong = [{ pattern = "an bike", misconception = "en.mis.article.an-by-letter" }, { pattern = "bike", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Say the next word aloud. Does it begin with a vowel sound?", ru = "Скажите следующее слово вслух. Оно начинается с гласного звука?", uz = "Keyingi soʻzni ovoz chiqarib ayting. U unli tovush bilan boshlanadimi?" },
        why = { en = "An goes before a vowel sound, a before a consonant sound: Timur has a bike, but he never rides it.", ru = "*An* — перед гласным звуком, *a* — перед согласным: *Timur has a bike, but he never rides it.*", uz = "*An* unli tovushdan oldin, *a* undoshdan oldin keladi: *Timur has a bike, but he never rides it.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.tricky.gap",
        n = 1,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "The museum closes for ___ (hour) at lunchtime.",
        answer = "an hour",
        instruction = "instr.gap-fill-article",
        accepted = ["an hour"],
        expected_wrong = [{ pattern = "a hour", misconception = "en.mis.article.an-by-letter" }, { pattern = "hour", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Listen to the first sound, don't look at the letter.", ru = "Слушайте первый звук, а не смотрите на букву.", uz = "Harfga qaramang, birinchi tovushni eshiting." },
        why = { en = "The first sound decides, not the letter: The museum closes for an hour at lunchtime.", ru = "Решает первый звук, а не буква: *The museum closes for an hour at lunchtime.*", uz = "Harf emas, birinchi tovush hal qiladi: *The museum closes for an hour at lunchtime.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.tricky.gap",
        n = 2,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "Our town has a theatre, but it doesn't have ___ (university).",
        answer = "a university",
        instruction = "instr.gap-fill-article",
        accepted = ["a university"],
        expected_wrong = [{ pattern = "an university", misconception = "en.mis.article.an-by-letter" }, { pattern = "university", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Listen to the first sound, don't look at the letter.", ru = "Слушайте первый звук, а не смотрите на букву.", uz = "Harfga qaramang, birinchi tovushni eshiting." },
        why = { en = "The first sound decides, not the letter: Our town has a theatre, but it doesn't have a university.", ru = "Решает первый звук, а не буква: *Our town has a theatre, but it doesn't have a university.*", uz = "Harf emas, birinchi tovush hal qiladi: *Our town has a theatre, but it doesn't have a university.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.tricky.gap",
        n = 3,
        kc = "en.gram.article.a-an-sound",
        difficulty = 3,
        stimulus = "Poland is ___ (European country).",
        answer = "a European country",
        instruction = "instr.gap-fill-article",
        accepted = ["a European country"],
        expected_wrong = [{ pattern = "an European country", misconception = "en.mis.article.an-by-letter" }, { pattern = "European country", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Listen to the first sound, don't look at the letter.", ru = "Слушайте первый звук, а не смотрите на букву.", uz = "Harfga qaramang, birinchi tovushni eshiting." },
        why = { en = "The first sound decides, not the letter: Poland is a European country.", ru = "Решает первый звук, а не буква: *Poland is a European country.*", uz = "Harf emas, birinchi tovush hal qiladi: *Poland is a European country.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.tricky.gap",
        n = 4,
        kc = "en.gram.article.a-an-sound",
        difficulty = 3,
        stimulus = "I got ___ (SMS) from the bank.",
        answer = "an SMS",
        instruction = "instr.gap-fill-article",
        accepted = ["an SMS"],
        expected_wrong = [{ pattern = "a SMS", misconception = "en.mis.article.an-by-letter" }, { pattern = "SMS", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Listen to the first sound, don't look at the letter.", ru = "Слушайте первый звук, а не смотрите на букву.", uz = "Harfga qaramang, birinchi tovushni eshiting." },
        why = { en = "The first sound decides, not the letter: I got an SMS from the bank.", ru = "Решает первый звук, а не буква: *I got an SMS from the bank.*", uz = "Harf emas, birinchi tovush hal qiladi: *I got an SMS from the bank.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.next.gap",
        n = 1,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "It's ___ (interesting book). Read it!",
        answer = "an interesting book",
        instruction = "instr.gap-fill-article",
        accepted = ["an interesting book"],
        expected_wrong = [{ pattern = "a interesting book", misconception = "en.mis.article.a-always" }, { pattern = "interesting book", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Which word comes right after the article?", ru = "Какое слово стоит сразу после артикля?", uz = "Artikldan keyin qaysi soʻz turibdi?" },
        why = { en = "The article looks at the very next word, here the adjective: It's an interesting book.", ru = "Артикль смотрит на ближайшее слово, здесь это прилагательное: *It's an interesting book.*", uz = "Artikl eng yaqin soʻzga qaraydi, bu yerda u sifat: *It's an interesting book.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.next.gap",
        n = 2,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "That's ___ (good idea).",
        answer = "a good idea",
        instruction = "instr.gap-fill-article",
        accepted = ["a good idea"],
        expected_wrong = [{ pattern = "an good idea", misconception = "en.mis.article.an-by-letter" }, { pattern = "good idea", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Which word comes right after the article?", ru = "Какое слово стоит сразу после артикля?", uz = "Artikldan keyin qaysi soʻz turibdi?" },
        why = { en = "The article looks at the very next word, here the adjective: That's a good idea.", ru = "Артикль смотрит на ближайшее слово, здесь это прилагательное: *That's a good idea.*", uz = "Artikl eng yaqin soʻzga qaraydi, bu yerda u sifat: *That's a good idea.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.next.gap",
        n = 3,
        kc = "en.gram.article.a-an-sound",
        difficulty = 2,
        stimulus = "My grandfather drives ___ (old car).",
        answer = "an old car",
        instruction = "instr.gap-fill-article",
        accepted = ["an old car"],
        expected_wrong = [{ pattern = "a old car", misconception = "en.mis.article.a-always" }, { pattern = "old car", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Which word comes right after the article?", ru = "Какое слово стоит сразу после артикля?", uz = "Artikldan keyin qaysi soʻz turibdi?" },
        why = { en = "The article looks at the very next word, here the adjective: My grandfather drives an old car.", ru = "Артикль смотрит на ближайшее слово, здесь это прилагательное: *My grandfather drives an old car.*", uz = "Artikl eng yaqin soʻzga qaraydi, bu yerda u sifat: *My grandfather drives an old car.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-a-an-sound",
        family = "practice.a-an-sound.next.gap",
        n = 4,
        kc = "en.gram.article.a-an-sound",
        difficulty = 3,
        stimulus = "She's ___ (honest person). You can trust her.",
        answer = "an honest person",
        instruction = "instr.gap-fill-article",
        accepted = ["an honest person"],
        expected_wrong = [{ pattern = "a honest person", misconception = "en.mis.article.an-by-letter" }, { pattern = "honest person", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Which word comes right after the article?", ru = "Какое слово стоит сразу после артикля?", uz = "Artikldan keyin qaysi soʻz turibdi?" },
        why = { en = "The article looks at the very next word, here the adjective: She's an honest person.", ru = "Артикль смотрит на ближайшее слово, здесь это прилагательное: *She's an honest person.*", uz = "Artikl eng yaqin soʻzga qaraydi, bu yerda u sifat: *She's an honest person.*" },
      },
  ],
}
