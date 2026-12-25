# Bank: en.gram.article.first-mention. Generated draft text, imported by
# tools/bank-import/bank_from_json.py; tasks are shown after review
# group `a1-practice-first-mention` is reviewed in ru and en.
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
        group = "practice-first-mention",
        family = "practice.first-mention.new.choice",
        n = 1,
        kc = "en.gram.article.first-mention",
        difficulty = 1,
        stimulus = "I can see ___ in the garden. Is it yours?",
        answer = "a cat",
        options = [{ text = "the cat", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { text = "cat", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the listener already know which one?", ru = "Слушатель уже знает, о чём именно речь?", uz = "Tinglovchi aynan qaysi biri ekanini biladimi?" },
        why = { en = "The listener hears about it for the first time, so a cat: I can see a cat in the garden.", ru = "Слушатель узнаёт об этом впервые, поэтому *a cat*: *I can see a cat in the garden.*", uz = "Tinglovchi buni birinchi marta eshityapti, shuning uchun *a cat*: *I can see a cat in the garden.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.new.choice",
        n = 2,
        kc = "en.gram.article.first-mention",
        difficulty = 1,
        stimulus = "There's ___ near our school. It's open till nine.",
        answer = "a café",
        options = [{ text = "the café", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { text = "café", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the listener already know which one?", ru = "Слушатель уже знает, о чём именно речь?", uz = "Tinglovchi aynan qaysi biri ekanini biladimi?" },
        why = { en = "The listener hears about it for the first time, so a café: There's a café near our school.", ru = "Слушатель узнаёт об этом впервые, поэтому *a café*: *There's a café near our school.*", uz = "Tinglovchi buni birinchi marta eshityapti, shuning uchun *a café*: *There's a café near our school.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.new.choice",
        n = 3,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "Yesterday I met ___ from Brazil. I'd never seen him before.",
        answer = "a man",
        options = [{ text = "the man", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { text = "man", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the listener already know which one?", ru = "Слушатель уже знает, о чём именно речь?", uz = "Tinglovchi aynan qaysi biri ekanini biladimi?" },
        why = { en = "The listener hears about it for the first time, so a man: Yesterday I met a man from Brazil.", ru = "Слушатель узнаёт об этом впервые, поэтому *a man*: *Yesterday I met a man from Brazil.*", uz = "Tinglovchi buni birinchi marta eshityapti, shuning uchun *a man*: *Yesterday I met a man from Brazil.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.job.choice",
        n = 1,
        kc = "en.gram.article.first-mention",
        difficulty = 1,
        stimulus = "My mother is ___.",
        answer = "a doctor",
        options = [{ text = "the doctor", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { text = "doctor", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Is this the only one, or one of many like it?", ru = "Это единственный такой или один из многих?", uz = "Bu yagonami yoki shunga oʻxshaganlardan bittasimi?" },
        why = { en = "We say what somebody or something is, one of many, so a doctor: My mother is a doctor.", ru = "Говорим, кто это или что это, один из многих, поэтому *a doctor*: *My mother is a doctor.*", uz = "Kim yoki nima ekanini aytamiz, koʻpdan bittasi, shuning uchun *a doctor*: *My mother is a doctor.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.job.choice",
        n = 2,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "Aziz wants to be ___.",
        answer = "a pilot",
        options = [{ text = "the pilot", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { text = "pilot", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Is this the only one, or one of many like it?", ru = "Это единственный такой или один из многих?", uz = "Bu yagonami yoki shunga oʻxshaganlardan bittasimi?" },
        why = { en = "We say what somebody or something is, one of many, so a pilot: Aziz wants to be a pilot.", ru = "Говорим, кто это или что это, один из многих, поэтому *a pilot*: *Aziz wants to be a pilot.*", uz = "Kim yoki nima ekanini aytamiz, koʻpdan bittasi, shuning uchun *a pilot*: *Aziz wants to be a pilot.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.any.choice",
        n = 1,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "I'm cold. Do you have ___?",
        answer = "a blanket",
        options = [{ text = "the blanket", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { text = "blanket", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the speaker mean one special thing, or will any of them do?", ru = "Говорящему нужна определённая вещь или подойдёт любая такая?", uz = "Gapiruvchiga aniq bir narsa kerakmi yoki istalgani boʻladimi?" },
        why = { en = "Any one will do, so a blanket: Do you have a blanket?", ru = "Подойдёт любой, поэтому *a blanket*: *Do you have a blanket?*", uz = "Istalgani boʻladi, shuning uchun *a blanket*: *Do you have a blanket?*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.any.choice",
        n = 2,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "It's raining. I need ___.",
        answer = "an umbrella",
        options = [{ text = "the umbrella", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { text = "umbrella", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the speaker mean one special thing, or will any of them do?", ru = "Говорящему нужна определённая вещь или подойдёт любая такая?", uz = "Gapiruvchiga aniq bir narsa kerakmi yoki istalgani boʻladimi?" },
        why = { en = "Any one will do, so an umbrella: I need an umbrella.", ru = "Подойдёт любой, поэтому *an umbrella*: *I need an umbrella.*", uz = "Istalgani boʻladi, shuning uchun *an umbrella*: *I need an umbrella.*" },
      },
    b.bank_task
      "choice"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.any.choice",
        n = 3,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "I have a headache. Is there ___ near here?",
        answer = "a pharmacy",
        options = [{ text = "the pharmacy", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { text = "pharmacy", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the speaker mean one special thing, or will any of them do?", ru = "Говорящему нужна определённая вещь или подойдёт любая такая?", uz = "Gapiruvchiga aniq bir narsa kerakmi yoki istalgani boʻladimi?" },
        why = { en = "Any one will do, so a pharmacy: Is there a pharmacy near here?", ru = "Подойдёт любой, поэтому *a pharmacy*: *Is there a pharmacy near here?*", uz = "Istalgani boʻladi, shuning uchun *a pharmacy*: *Is there a pharmacy near here?*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.new.find",
        n = 1,
        kc = "en.gram.article.first-mention",
        difficulty = 1,
        stimulus = "Look! There's the bird in our kitchen.",
        answer = "the bird",
        options = [{ text = "Look", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { text = "in our kitchen", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }],
        hint = { en = "Does the listener already know which one?", ru = "Слушатель уже знает, о чём именно речь?", uz = "Tinglovchi aynan qaysi biri ekanini biladimi?" },
        why = { en = "The listener hears about it for the first time, so a bird: There's a bird in our kitchen.", ru = "Слушатель узнаёт об этом впервые, поэтому *a bird*: *There's a bird in our kitchen.*", uz = "Tinglovchi buni birinchi marta eshityapti, shuning uchun *a bird*: *There's a bird in our kitchen.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.new.find",
        n = 2,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "I have idea! Let's go to the lake.",
        answer = "idea",
        options = [{ text = "I have", misconception = "en.mis.article.omission-l1" }, { text = "to the lake", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the listener already know which one?", ru = "Слушатель уже знает, о чём именно речь?", uz = "Tinglovchi aynan qaysi biri ekanini biladimi?" },
        why = { en = "The listener hears about it for the first time, so an idea: I have an idea!", ru = "Слушатель узнаёт об этом впервые, поэтому *an idea*: *I have an idea!*", uz = "Tinglovchi buni birinchi marta eshityapti, shuning uchun *an idea*: *I have an idea!*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.job.find",
        n = 1,
        kc = "en.gram.article.first-mention",
        difficulty = 1,
        stimulus = "My brother is student in Tashkent.",
        answer = "is student",
        options = [{ text = "My brother", misconception = "en.mis.article.omission-l1" }, { text = "in Tashkent", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Is this the only one, or one of many like it?", ru = "Это единственный такой или один из многих?", uz = "Bu yagonami yoki shunga oʻxshaganlardan bittasimi?" },
        why = { en = "We say what somebody or something is, one of many, so is a student: My brother is a student in Tashkent.", ru = "Говорим, кто это или что это, один из многих, поэтому *is a student*: *My brother is a student in Tashkent.*", uz = "Kim yoki nima ekanini aytamiz, koʻpdan bittasi, shuning uchun *is a student*: *My brother is a student in Tashkent.*" },
      },
    b.bank_task
      "find_error"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.any.find",
        n = 1,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "I'm hungry. Let's buy sandwich at the station.",
        answer = "sandwich",
        options = [{ text = "I'm hungry", misconception = "en.mis.article.omission-l1" }, { text = "at the station", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the speaker mean one special thing, or will any of them do?", ru = "Говорящему нужна определённая вещь или подойдёт любая такая?", uz = "Gapiruvchiga aniq bir narsa kerakmi yoki istalgani boʻladimi?" },
        why = { en = "Any one will do, so a sandwich: Let's buy a sandwich at the station.", ru = "Подойдёт любой, поэтому *a sandwich*: *Let's buy a sandwich at the station.*", uz = "Istalgani boʻladi, shuning uchun *a sandwich*: *Let's buy a sandwich at the station.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.new.gap",
        n = 1,
        kc = "en.gram.article.first-mention",
        difficulty = 1,
        stimulus = "We have ___ (dog). Its name is Rex.",
        answer = "a dog",
        instruction = "instr.gap-fill-article",
        accepted = ["a dog"],
        expected_wrong = [{ pattern = "the dog", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "dog", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the listener already know which one?", ru = "Слушатель уже знает, о чём именно речь?", uz = "Tinglovchi aynan qaysi biri ekanini biladimi?" },
        why = { en = "The listener hears about it for the first time, so a dog: We have a dog.", ru = "Слушатель узнаёт об этом впервые, поэтому *a dog*: *We have a dog.*", uz = "Tinglovchi buni birinchi marta eshityapti, shuning uchun *a dog*: *We have a dog.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.new.gap",
        n = 2,
        kc = "en.gram.article.first-mention",
        difficulty = 1,
        stimulus = "Timur lives in ___ (small flat) on the fifth floor.",
        answer = "a small flat",
        instruction = "instr.gap-fill-article",
        accepted = ["a small flat"],
        expected_wrong = [{ pattern = "the small flat", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "small flat", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the listener already know which one?", ru = "Слушатель уже знает, о чём именно речь?", uz = "Tinglovchi aynan qaysi biri ekanini biladimi?" },
        why = { en = "The listener hears about it for the first time, so a small flat: Timur lives in a small flat on the fifth floor.", ru = "Слушатель узнаёт об этом впервые, поэтому *a small flat*: *Timur lives in a small flat on the fifth floor.*", uz = "Tinglovchi buni birinchi marta eshityapti, shuning uchun *a small flat*: *Timur lives in a small flat on the fifth floor.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.new.gap",
        n = 3,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "Listen to this! I found ___ (wallet) in the street this morning.",
        answer = "a wallet",
        instruction = "instr.gap-fill-article",
        accepted = ["a wallet"],
        expected_wrong = [{ pattern = "the wallet", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "wallet", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the listener already know which one?", ru = "Слушатель уже знает, о чём именно речь?", uz = "Tinglovchi aynan qaysi biri ekanini biladimi?" },
        why = { en = "The listener hears about it for the first time, so a wallet: I found a wallet in the street this morning.", ru = "Слушатель узнаёт об этом впервые, поэтому *a wallet*: *I found a wallet in the street this morning.*", uz = "Tinglovchi buni birinchi marta eshityapti, shuning uchun *a wallet*: *I found a wallet in the street this morning.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.new.gap",
        n = 4,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "There's ___ (message) for you from somebody called Anna.",
        answer = "a message",
        instruction = "instr.gap-fill-article",
        accepted = ["a message"],
        expected_wrong = [{ pattern = "the message", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "message", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the listener already know which one?", ru = "Слушатель уже знает, о чём именно речь?", uz = "Tinglovchi aynan qaysi biri ekanini biladimi?" },
        why = { en = "The listener hears about it for the first time, so a message: There's a message for you from somebody called Anna.", ru = "Слушатель узнаёт об этом впервые, поэтому *a message*: *There's a message for you from somebody called Anna.*", uz = "Tinglovchi buni birinchi marta eshityapti, shuning uchun *a message*: *There's a message for you from somebody called Anna.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.job.gap",
        n = 1,
        kc = "en.gram.article.first-mention",
        difficulty = 1,
        stimulus = "Laylo is ___ (nurse). She often works at night.",
        answer = "a nurse",
        instruction = "instr.gap-fill-article",
        accepted = ["a nurse"],
        expected_wrong = [{ pattern = "the nurse", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "nurse", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Is this the only one, or one of many like it?", ru = "Это единственный такой или один из многих?", uz = "Bu yagonami yoki shunga oʻxshaganlardan bittasimi?" },
        why = { en = "We say what somebody or something is, one of many, so a nurse: Laylo is a nurse.", ru = "Говорим, кто это или что это, один из многих, поэтому *a nurse*: *Laylo is a nurse.*", uz = "Kim yoki nima ekanini aytamiz, koʻpdan bittasi, shuning uchun *a nurse*: *Laylo is a nurse.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.job.gap",
        n = 2,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "My uncle was ___ (driver) for thirty years.",
        answer = "a driver",
        instruction = "instr.gap-fill-article",
        accepted = ["a driver"],
        expected_wrong = [{ pattern = "the driver", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "driver", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Is this the only one, or one of many like it?", ru = "Это единственный такой или один из многих?", uz = "Bu yagonami yoki shunga oʻxshaganlardan bittasimi?" },
        why = { en = "We say what somebody or something is, one of many, so a driver: My uncle was a driver for thirty years.", ru = "Говорим, кто это или что это, один из многих, поэтому *a driver*: *My uncle was a driver for thirty years.*", uz = "Kim yoki nima ekanini aytamiz, koʻpdan bittasi, shuning uchun *a driver*: *My uncle was a driver for thirty years.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.job.gap",
        n = 3,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "Tennis is ___ (game) for two or four people.",
        answer = "a game",
        instruction = "instr.gap-fill-article",
        accepted = ["a game"],
        expected_wrong = [{ pattern = "the game", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "game", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Is this the only one, or one of many like it?", ru = "Это единственный такой или один из многих?", uz = "Bu yagonami yoki shunga oʻxshaganlardan bittasimi?" },
        why = { en = "We say what somebody or something is, one of many, so a game: Tennis is a game for two or four people.", ru = "Говорим, кто это или что это, один из многих, поэтому *a game*: *Tennis is a game for two or four people.*", uz = "Kim yoki nima ekanini aytamiz, koʻpdan bittasi, shuning uchun *a game*: *Tennis is a game for two or four people.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.job.gap",
        n = 4,
        kc = "en.gram.article.first-mention",
        difficulty = 3,
        stimulus = "What's this? — It's ___ (tool) for opening bottles.",
        answer = "a tool",
        instruction = "instr.gap-fill-article",
        accepted = ["a tool"],
        expected_wrong = [{ pattern = "the tool", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "tool", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Is this the only one, or one of many like it?", ru = "Это единственный такой или один из многих?", uz = "Bu yagonami yoki shunga oʻxshaganlardan bittasimi?" },
        why = { en = "We say what somebody or something is, one of many, so a tool: It's a tool for opening bottles.", ru = "Говорим, кто это или что это, один из многих, поэтому *a tool*: *It's a tool for opening bottles.*", uz = "Kim yoki nima ekanini aytamiz, koʻpdan bittasi, shuning uchun *a tool*: *It's a tool for opening bottles.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.any.gap",
        n = 1,
        kc = "en.gram.article.first-mention",
        difficulty = 1,
        stimulus = "Can I ask ___ (question)?",
        answer = "a question",
        instruction = "instr.gap-fill-article",
        accepted = ["a question"],
        expected_wrong = [{ pattern = "the question", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "question", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the speaker mean one special thing, or will any of them do?", ru = "Говорящему нужна определённая вещь или подойдёт любая такая?", uz = "Gapiruvchiga aniq bir narsa kerakmi yoki istalgani boʻladimi?" },
        why = { en = "Any one will do, so a question: Can I ask a question?", ru = "Подойдёт любой, поэтому *a question*: *Can I ask a question?*", uz = "Istalgani boʻladi, shuning uchun *a question*: *Can I ask a question?*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.any.gap",
        n = 2,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "We're looking for ___ (hotel) near the beach. Can you help us?",
        answer = "a hotel",
        instruction = "instr.gap-fill-article",
        accepted = ["a hotel"],
        expected_wrong = [{ pattern = "the hotel", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "hotel", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the speaker mean one special thing, or will any of them do?", ru = "Говорящему нужна определённая вещь или подойдёт любая такая?", uz = "Gapiruvchiga aniq bir narsa kerakmi yoki istalgani boʻladimi?" },
        why = { en = "Any one will do, so a hotel: We're looking for a hotel near the beach.", ru = "Подойдёт любой, поэтому *a hotel*: *We're looking for a hotel near the beach.*", uz = "Istalgani boʻladi, shuning uchun *a hotel*: *We're looking for a hotel near the beach.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.any.gap",
        n = 3,
        kc = "en.gram.article.first-mention",
        difficulty = 2,
        stimulus = "My phone is very old. I want to buy ___ (new phone).",
        answer = "a new phone",
        instruction = "instr.gap-fill-article",
        accepted = ["a new phone"],
        expected_wrong = [{ pattern = "the new phone", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "new phone", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the speaker mean one special thing, or will any of them do?", ru = "Говорящему нужна определённая вещь или подойдёт любая такая?", uz = "Gapiruvchiga aniq bir narsa kerakmi yoki istalgani boʻladimi?" },
        why = { en = "Any one will do, so a new phone: I want to buy a new phone.", ru = "Подойдёт любой, поэтому *a new phone*: *I want to buy a new phone.*", uz = "Istalgani boʻladi, shuning uchun *a new phone*: *I want to buy a new phone.*" },
      },
    b.bank_task
      "gap_fill"
      {
        group = "practice-first-mention",
        family = "practice.first-mention.any.gap",
        n = 4,
        kc = "en.gram.article.first-mention",
        difficulty = 3,
        stimulus = "I can't eat soup without ___ (spoon).",
        answer = "a spoon",
        instruction = "instr.gap-fill-article",
        accepted = ["a spoon"],
        expected_wrong = [{ pattern = "the spoon", misconception = "en.mis.article.the-for-new", confuses_with = "en.gram.article.second-mention" }, { pattern = "spoon", misconception = "en.mis.article.omission-l1" }],
        hint = { en = "Does the speaker mean one special thing, or will any of them do?", ru = "Говорящему нужна определённая вещь или подойдёт любая такая?", uz = "Gapiruvchiga aniq bir narsa kerakmi yoki istalgani boʻladimi?" },
        why = { en = "Any one will do, so a spoon: I can't eat soup without a spoon.", ru = "Подойдёт любой, поэтому *a spoon*: *I can't eat soup without a spoon.*", uz = "Istalgani boʻladi, shuning uchun *a spoon*: *I can't eat soup without a spoon.*" },
      },
  ],
}
