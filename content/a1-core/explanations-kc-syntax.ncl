# CEFR A1 core: short explanations for continuous, modals, imperatives and questions.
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
    expl ids.kc.continuous_affirmative "continuous-affirmative" "en"
      "I am reading now. She is cooking dinner. Use am/is/are + verb-ing for an action happening now."
      "They are playing outside." "It is raining.",
    expl ids.kc.continuous_affirmative "continuous-affirmative" "ru"
      "*I am reading now. She is cooking dinner.* Для действия, которое происходит сейчас, нужно am/is/are + глагол с -ing."
      "They are playing outside." "It is raining.",
    expl ids.kc.continuous_affirmative "continuous-affirmative" "uz"
      "*I am reading now. She is cooking dinner.* Hozir boʻlayotgan ish-harakat uchun am/is/are + feʼlning -ing shakli ishlatiladi."
      "They are playing outside." "It is raining.",

    expl ids.kc.continuous_questions "continuous-questions" "en"
      "Are you listening? Is he working? Put am/is/are before the subject and keep the -ing form."
      "Is she sleeping?" "Are they coming?",
    expl ids.kc.continuous_questions "continuous-questions" "ru"
      "*Are you listening? Is he working?* am/is/are ставится перед подлежащим, форма с -ing сохраняется."
      "Is she sleeping?" "Are they coming?",
    expl ids.kc.continuous_questions "continuous-questions" "uz"
      "*Are you listening? Is he working?* am/is/are egadan oldin turadi, -ing shakli saqlanadi."
      "Is she sleeping?" "Are they coming?",

    expl ids.kc.can_ability "can-ability" "en"
      "I can swim. She can speak English. Use can + base verb for every subject; no -s and no do."
      "They can help you." "He can drive.",
    expl ids.kc.can_ability "can-ability" "ru"
      "*I can swim. She can speak English.* can + глагол в начальной форме для всех лиц; без -s и без do."
      "They can help you." "He can drive.",
    expl ids.kc.can_ability "can-ability" "uz"
      "*I can swim. She can speak English.* Barcha shaxslar uchun can + feʼlning asosiy shakli; -s ham, do ham yoʻq."
      "They can help you." "He can drive.",

    expl ids.kc.can_requests "can-requests" "en"
      "Can I open the window? Can you help me? Use Can I/you + base verb to ask for something or permission."
      "Can I have some water?" "Can you repeat that?",
    expl ids.kc.can_requests "can-requests" "ru"
      "*Can I open the window? Can you help me?* Can I/you + глагол в начальной форме — просьба или разрешение."
      "Can I have some water?" "Can you repeat that?",
    expl ids.kc.can_requests "can-requests" "uz"
      "*Can I open the window? Can you help me?* Can I/you + feʼlning asosiy shakli iltimos yoki ruxsat uchun ishlatiladi."
      "Can I have some water?" "Can you repeat that?",

    expl ids.kc.imperative "imperative" "en"
      "Open the door. Please sit down. Use the base verb without a subject; for a negative, say Don't + verb."
      "Turn left." "Don't touch the wall.",
    expl ids.kc.imperative "imperative" "ru"
      "*Open the door. Please sit down.* Глагол в начальной форме без подлежащего; отрицание — Don't + глагол."
      "Turn left." "Don't touch the wall.",
    expl ids.kc.imperative "imperative" "uz"
      "*Open the door. Please sit down.* Ega qoʻshilmaydi, feʼlning asosiy shakli ishlatiladi; inkor uchun Don't + feʼl."
      "Turn left." "Don't touch the wall.",

    expl ids.kc.question_words "question-words" "en"
      "Where do you live? What is your name? The question word comes first and asks for the information you need."
      "When does the lesson start?" "Who is your teacher?",
    expl ids.kc.question_words "question-words" "ru"
      "*Where do you live? What is your name?* Вопросительное слово стоит первым и показывает, какая информация нужна."
      "When does the lesson start?" "Who is your teacher?",
    expl ids.kc.question_words "question-words" "uz"
      "*Where do you live? What is your name?* Savol soʻzi birinchi turadi va qanday maʼlumot kerakligini koʻrsatadi."
      "When does the lesson start?" "Who is your teacher?",
  ],
} | s.File
