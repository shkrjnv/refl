# Bank: en.gram.article.second-mention. Generated draft text, imported by
# tools/bank-import/bank_from_json.py; tasks are shown after review
# group `a1-practice-second-mention` is reviewed in ru and en.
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
        group = "practice-second-mention",
        family = "practice.second-mention.again.choice",
        n = 1,
        kc = "en.gram.article.second-mention",
        difficulty = 1,
        stimulus = "I bought a shirt and a tie. ___ was cheap, but the tie wasn't.",
        answer = "The shirt",
        options = [{ text = "A shirt", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "Shirt", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Have we already heard about it in this story?", ru = "О нём в этой истории уже говорили?", uz = "Bu hikoyada u haqda allaqachon aytilganmi?" },
        why = { en = "It was named before, so now it is The shirt: The shirt was cheap, but the tie wasn't.", ru = "Его уже назвали раньше, поэтому теперь *The shirt*: *The shirt was cheap, but the tie wasn't.*", uz = "U oldin aytilgan, shuning uchun endi *The shirt*: *The shirt was cheap, but the tie wasn't.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.again.choice",
        n = 2,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "We saw a film last night. ___ was too long.",
        answer = "The film",
        options = [{ text = "A film", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "Film", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Have we already heard about it in this story?", ru = "О нём в этой истории уже говорили?", uz = "Bu hikoyada u haqda allaqachon aytilganmi?" },
        why = { en = "It was named before, so now it is The film: The film was too long.", ru = "Его уже назвали раньше, поэтому теперь *The film*: *The film was too long.*", uz = "U oldin aytilgan, shuning uchun endi *The film*: *The film was too long.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.again.choice",
        n = 3,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "There's a cat and a dog in the yard. ___ is asleep under the car.",
        answer = "The cat",
        options = [{ text = "A cat", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "Cat", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Have we already heard about it in this story?", ru = "О нём в этой истории уже говорили?", uz = "Bu hikoyada u haqda allaqachon aytilganmi?" },
        why = { en = "It was named before, so now it is The cat: The cat is asleep under the car.", ru = "Его уже назвали раньше, поэтому теперь *The cat*: *The cat is asleep under the car.*", uz = "U oldin aytilgan, shuning uchun endi *The cat*: *The cat is asleep under the car.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.only.choice",
        n = 1,
        kc = "en.gram.article.second-mention",
        difficulty = 1,
        stimulus = "Where's Timur? — He's in ___, making tea.",
        answer = "the kitchen",
        options = [{ text = "a kitchen", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "kitchen", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "How many of them are there here? Could we mean another one?", ru = "Сколько их здесь? Можно ли иметь в виду другой?", uz = "Bu yerda u nechta? Boshqasini nazarda tutsa boʻladimi?" },
        why = { en = "There is only one that we can mean, so the kitchen: He's in the kitchen, making tea.", ru = "Иметь в виду можно только один, поэтому *the kitchen*: *He's in the kitchen, making tea.*", uz = "Faqat bittasini nazarda tutish mumkin, shuning uchun *the kitchen*: *He's in the kitchen, making tea.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.only.choice",
        n = 2,
        kc = "en.gram.article.second-mention",
        difficulty = 1,
        stimulus = "___ is very bright today. Where are my sunglasses?",
        answer = "The sun",
        options = [{ text = "A sun", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "Sun", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "How many of them are there here? Could we mean another one?", ru = "Сколько их здесь? Можно ли иметь в виду другой?", uz = "Bu yerda u nechta? Boshqasini nazarda tutsa boʻladimi?" },
        why = { en = "There is only one that we can mean, so The sun: The sun is very bright today.", ru = "Иметь в виду можно только один, поэтому *The sun*: *The sun is very bright today.*", uz = "Faqat bittasini nazarda tutish mumkin, shuning uchun *The sun*: *The sun is very bright today.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.only.choice",
        n = 3,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "What is ___ of Japan?",
        answer = "the capital",
        options = [{ text = "a capital", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "capital", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "How many of them are there here? Could we mean another one?", ru = "Сколько их здесь? Можно ли иметь в виду другой?", uz = "Bu yerda u nechta? Boshqasini nazarda tutsa boʻladimi?" },
        why = { en = "There is only one that we can mean, so the capital: What is the capital of Japan?", ru = "Иметь в виду можно только один, поэтому *the capital*: *What is the capital of Japan?*", uz = "Faqat bittasini nazarda tutish mumkin, shuning uchun *the capital*: *What is the capital of Japan?*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.which.choice",
        n = 1,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "Who is ___ in this photo?",
        answer = "the girl",
        options = [{ text = "a girl", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "girl", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Do the other words tell us which one it is?", ru = "Другие слова объясняют, какой именно?", uz = "Boshqa soʻzlar aynan qaysi biri ekanini aytadimi?" },
        why = { en = "The sentence tells us which one, so the girl: Who is the girl in this photo?", ru = "Фраза сама говорит, какой именно, поэтому *the girl*: *Who is the girl in this photo?*", uz = "Gapning oʻzi qaysi biri ekanini aytadi, shuning uchun *the girl*: *Who is the girl in this photo?*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.which.choice",
        n = 2,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "Can you give me back ___ that I lent you last week?",
        answer = "the book",
        options = [{ text = "a book", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "book", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Do the other words tell us which one it is?", ru = "Другие слова объясняют, какой именно?", uz = "Boshqa soʻzlar aynan qaysi biri ekanini aytadimi?" },
        why = { en = "The sentence tells us which one, so the book: Can you give me back the book that I lent you last week?", ru = "Фраза сама говорит, какой именно, поэтому *the book*: *Can you give me back the book that I lent you last week?*", uz = "Gapning oʻzi qaysi biri ekanini aytadi, shuning uchun *the book*: *Can you give me back the book that I lent you last week?*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.only.find",
        n = 1,
        kc = "en.gram.article.second-mention",
        difficulty = 1,
        stimulus = "Please close window. It's cold in here.",
        answer = "window",
        options = [{ text = "Please close", misconception = "en.mis.article.omission-l1" }, { text = "in here", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "How many of them are there here? Could we mean another one?", ru = "Сколько их здесь? Можно ли иметь в виду другой?", uz = "Bu yerda u nechta? Boshqasini nazarda tutsa boʻladimi?" },
        why = { en = "There is only one that we can mean, so the window: Please close the window.", ru = "Иметь в виду можно только один, поэтому *the window*: *Please close the window.*", uz = "Faqat bittasini nazarda tutish mumkin, shuning uchun *the window*: *Please close the window.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.only.find",
        n = 2,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "Two men walked on a moon in July 1969.",
        answer = "a moon",
        options = [{ text = "Two men", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "in July", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }],
        hint = { en = "How many of them are there here? Could we mean another one?", ru = "Сколько их здесь? Можно ли иметь в виду другой?", uz = "Bu yerda u nechta? Boshqasini nazarda tutsa boʻladimi?" },
        why = { en = "There is only one that we can mean, so the moon: Two men walked on the moon in July 1969.", ru = "Иметь в виду можно только один, поэтому *the moon*: *Two men walked on the moon in July 1969.*", uz = "Faqat bittasini nazarda tutish mumkin, shuning uchun *the moon*: *Two men walked on the moon in July 1969.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.which.find",
        n = 1,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "What's a name of your street?",
        answer = "a name",
        options = [{ text = "What's", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { text = "your street", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }],
        hint = { en = "Do the other words tell us which one it is?", ru = "Другие слова объясняют, какой именно?", uz = "Boshqa soʻzlar aynan qaysi biri ekanini aytadimi?" },
        why = { en = "The sentence tells us which one, so the name: What's the name of your street?", ru = "Фраза сама говорит, какой именно, поэтому *the name*: *What's the name of your street?*", uz = "Gapning oʻzi qaysi biri ekanini aytadi, shuning uchun *the name*: *What's the name of your street?*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.which.find",
        n = 2,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "I like colour of your new car.",
        answer = "colour",
        options = [{ text = "I like", misconception = "en.mis.article.omission-l1" }, { text = "your new car", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Do the other words tell us which one it is?", ru = "Другие слова объясняют, какой именно?", uz = "Boshqa soʻzlar aynan qaysi biri ekanini aytadimi?" },
        why = { en = "The sentence tells us which one, so the colour: I like the colour of your new car.", ru = "Фраза сама говорит, какой именно, поэтому *the colour*: *I like the colour of your new car.*", uz = "Gapning oʻzi qaysi biri ekanini aytadi, shuning uchun *the colour*: *I like the colour of your new car.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.again.gap",
        n = 1,
        kc = "en.gram.article.second-mention",
        difficulty = 1,
        stimulus = "I had a sandwich and an apple for lunch. ___ (sandwich) was very good.",
        answer = "The sandwich",
        instruction = "instr.gap-fill-article",
        accepted = ["The sandwich"],
        expected_wrong = [{ pattern = "A sandwich", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "Sandwich", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Have we already heard about it in this story?", ru = "О нём в этой истории уже говорили?", uz = "Bu hikoyada u haqda allaqachon aytilganmi?" },
        why = { en = "It was named before, so now it is The sandwich: The sandwich was very good.", ru = "Его уже назвали раньше, поэтому теперь *The sandwich*: *The sandwich was very good.*", uz = "U oldin aytilgan, shuning uchun endi *The sandwich*: *The sandwich was very good.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.again.gap",
        n = 2,
        kc = "en.gram.article.second-mention",
        difficulty = 1,
        stimulus = "A man and a woman got on the bus. ___ (woman) sat next to me.",
        answer = "The woman",
        instruction = "instr.gap-fill-article",
        accepted = ["The woman"],
        expected_wrong = [{ pattern = "A woman", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "Woman", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Have we already heard about it in this story?", ru = "О нём в этой истории уже говорили?", uz = "Bu hikoyada u haqda allaqachon aytilganmi?" },
        why = { en = "It was named before, so now it is The woman: The woman sat next to me.", ru = "Его уже назвали раньше, поэтому теперь *The woman*: *The woman sat next to me.*", uz = "U oldin aytilgan, shuning uchun endi *The woman*: *The woman sat next to me.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.again.gap",
        n = 3,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "Dilnoza wrote a poem. She read ___ (poem) to her class.",
        answer = "the poem",
        instruction = "instr.gap-fill-article",
        accepted = ["the poem"],
        expected_wrong = [{ pattern = "a poem", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "poem", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Have we already heard about it in this story?", ru = "О нём в этой истории уже говорили?", uz = "Bu hikoyada u haqda allaqachon aytilganmi?" },
        why = { en = "It was named before, so now it is the poem: She read the poem to her class.", ru = "Его уже назвали раньше, поэтому теперь *the poem*: *She read the poem to her class.*", uz = "U oldin aytilgan, shuning uchun endi *the poem*: *She read the poem to her class.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.again.gap",
        n = 4,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "I found a key in the car, but ___ (key) doesn't open this door.",
        answer = "the key",
        instruction = "instr.gap-fill-article",
        accepted = ["the key"],
        expected_wrong = [{ pattern = "a key", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "key", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Have we already heard about it in this story?", ru = "О нём в этой истории уже говорили?", uz = "Bu hikoyada u haqda allaqachon aytilganmi?" },
        why = { en = "It was named before, so now it is the key: I found a key in the car, but the key doesn't open this door.", ru = "Его уже назвали раньше, поэтому теперь *the key*: *I found a key in the car, but the key doesn't open this door.*", uz = "U oldin aytilgan, shuning uchun endi *the key*: *I found a key in the car, but the key doesn't open this door.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.only.gap",
        n = 1,
        kc = "en.gram.article.second-mention",
        difficulty = 1,
        stimulus = "Can you answer ___ (phone)? I'm in the shower.",
        answer = "the phone",
        instruction = "instr.gap-fill-article",
        accepted = ["the phone"],
        expected_wrong = [{ pattern = "a phone", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "phone", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "How many of them are there here? Could we mean another one?", ru = "Сколько их здесь? Можно ли иметь в виду другой?", uz = "Bu yerda u nechta? Boshqasini nazarda tutsa boʻladimi?" },
        why = { en = "There is only one that we can mean, so the phone: Can you answer the phone?", ru = "Иметь в виду можно только один, поэтому *the phone*: *Can you answer the phone?*", uz = "Faqat bittasini nazarda tutish mumkin, shuning uchun *the phone*: *Can you answer the phone?*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.only.gap",
        n = 2,
        kc = "en.gram.article.second-mention",
        difficulty = 1,
        stimulus = "Look at ___ (board), please, and read the first sentence.",
        answer = "the board",
        instruction = "instr.gap-fill-article",
        accepted = ["the board"],
        expected_wrong = [{ pattern = "a board", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "board", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "How many of them are there here? Could we mean another one?", ru = "Сколько их здесь? Можно ли иметь в виду другой?", uz = "Bu yerda u nechta? Boshqasini nazarda tutsa boʻladimi?" },
        why = { en = "There is only one that we can mean, so the board: Look at the board, please, and read the first sentence.", ru = "Иметь в виду можно только один, поэтому *the board*: *Look at the board, please, and read the first sentence.*", uz = "Faqat bittasini nazarda tutish mumkin, shuning uchun *the board*: *Look at the board, please, and read the first sentence.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.only.gap",
        n = 3,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "What time does ___ (sun) set in December?",
        answer = "the sun",
        instruction = "instr.gap-fill-article",
        accepted = ["the sun"],
        expected_wrong = [{ pattern = "a sun", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "sun", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "How many of them are there here? Could we mean another one?", ru = "Сколько их здесь? Можно ли иметь в виду другой?", uz = "Bu yerda u nechta? Boshqasini nazarda tutsa boʻladimi?" },
        why = { en = "There is only one that we can mean, so the sun: What time does the sun set in December?", ru = "Иметь в виду можно только один, поэтому *the sun*: *What time does the sun set in December?*", uz = "Faqat bittasini nazarda tutish mumkin, shuning uchun *the sun*: *What time does the sun set in December?*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.only.gap",
        n = 4,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "We live on ___ (top floor), and there is no lift.",
        answer = "the top floor",
        instruction = "instr.gap-fill-article",
        accepted = ["the top floor"],
        expected_wrong = [{ pattern = "a top floor", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "top floor", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "How many of them are there here? Could we mean another one?", ru = "Сколько их здесь? Можно ли иметь в виду другой?", uz = "Bu yerda u nechta? Boshqasini nazarda tutsa boʻladimi?" },
        why = { en = "There is only one that we can mean, so the top floor: We live on the top floor, and there is no lift.", ru = "Иметь в виду можно только один, поэтому *the top floor*: *We live on the top floor, and there is no lift.*", uz = "Faqat bittasini nazarda tutish mumkin, shuning uchun *the top floor*: *We live on the top floor, and there is no lift.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.which.gap",
        n = 1,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "Where is ___ (milk) that I bought this morning?",
        answer = "the milk",
        instruction = "instr.gap-fill-article",
        accepted = ["the milk"],
        expected_wrong = [{ pattern = "a milk", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "milk", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Do the other words tell us which one it is?", ru = "Другие слова объясняют, какой именно?", uz = "Boshqa soʻzlar aynan qaysi biri ekanini aytadimi?" },
        why = { en = "The sentence tells us which one, so the milk: Where is the milk that I bought this morning?", ru = "Фраза сама говорит, какой именно, поэтому *the milk*: *Where is the milk that I bought this morning?*", uz = "Gapning oʻzi qaysi biri ekanini aytadi, shuning uchun *the milk*: *Where is the milk that I bought this morning?*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.which.gap",
        n = 2,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "___ (end) of the film was sad.",
        answer = "The end",
        instruction = "instr.gap-fill-article",
        accepted = ["The end"],
        expected_wrong = [{ pattern = "An end", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "End", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Do the other words tell us which one it is?", ru = "Другие слова объясняют, какой именно?", uz = "Boshqa soʻzlar aynan qaysi biri ekanini aytadimi?" },
        why = { en = "The sentence tells us which one, so The end: The end of the film was sad.", ru = "Фраза сама говорит, какой именно, поэтому *The end*: *The end of the film was sad.*", uz = "Gapning oʻzi qaysi biri ekanini aytadi, shuning uchun *The end*: *The end of the film was sad.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.which.gap",
        n = 3,
        kc = "en.gram.article.second-mention",
        difficulty = 2,
        stimulus = "Who are ___ (people) at that table?",
        answer = "the people",
        instruction = "instr.gap-fill-article",
        accepted = ["the people"],
        expected_wrong = [{ pattern = "a people", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "people", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Do the other words tell us which one it is?", ru = "Другие слова объясняют, какой именно?", uz = "Boshqa soʻzlar aynan qaysi biri ekanini aytadimi?" },
        why = { en = "The sentence tells us which one, so the people: Who are the people at that table?", ru = "Фраза сама говорит, какой именно, поэтому *the people*: *Who are the people at that table?*", uz = "Gapning oʻzi qaysi biri ekanini aytadi, shuning uchun *the people*: *Who are the people at that table?*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-second-mention",
        family = "practice.second-mention.which.gap",
        n = 4,
        kc = "en.gram.article.second-mention",
        difficulty = 3,
        stimulus = "Timur is ___ (boy) in the red jacket.",
        answer = "the boy",
        instruction = "instr.gap-fill-article",
        accepted = ["the boy"],
        expected_wrong = [{ pattern = "a boy", misconception = "en.mis.article.a-for-known", confuses_with = "en.gram.article.first-mention" }, { pattern = "boy", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Do the other words tell us which one it is?", ru = "Другие слова объясняют, какой именно?", uz = "Boshqa soʻzlar aynan qaysi biri ekanini aytadimi?" },
        why = { en = "The sentence tells us which one, so the boy: Timur is the boy in the red jacket.", ru = "Фраза сама говорит, какой именно, поэтому *the boy*: *Timur is the boy in the red jacket.*", uz = "Gapning oʻzi qaysi biri ekanini aytadi, shuning uchun *the boy*: *Timur is the boy in the red jacket.*" },
      },
  ],
}
