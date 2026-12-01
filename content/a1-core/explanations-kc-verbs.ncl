# CEFR A1 core: short explanations for be, there is/are and the present simple.
# Pilot rewrite (chat, 2026-12-01): example first, one reason, one L1 contrast where it helps,
# bolder voice v2: a teacher talking, small scenes, humour in rules too (never in error feedback). Every body changed, so every record needs Hara's review again.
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
    expl ids.kc.be_affirmative "be-affirmative" "en"
      "*I **am** hungry. She **is** at home. They **are** late.* In many languages \"I hungry\" is a complete sentence. In English *am* has to stand between *I* and *hungry*. Learn the three: *I am*, *he/she/it is*, *you/we/they are*. Out loud they shrink to *I'm, she's, they're*."
      "My cat is the boss at home." "We're in Samarkand, and it's hot.",
    expl ids.kc.be_affirmative "be-affirmative" "ru"
      "*I **am** hungry. She **is** at home. They **are** late.* По-русски «я голоден» и так целое предложение. В английском между *I* и *hungry* обязательно стоит *am*. Запомните тройку: *I am*, *he/she/it is*, *you/we/they are*. Вслух они сжимаются: *I'm, she's, they're*."
      "My cat is the boss at home." "We're in Samarkand, and it's hot.",
    expl ids.kc.be_affirmative "be-affirmative" "uz"
      "*I **am** hungry. She **is** at home. They **are** late.* Oʻzbekchada «men ochman» deyish uchun boshqa soʻz kerak emas. Inglizchada *I* bilan *hungry* orasida albatta *am* turadi. Uchtasini eslab qoling: *I am*, *he/she/it is*, *you/we/they are*. Gapirganda ular qisqaradi: *I'm, she's, they're*."
      "My cat is the boss at home." "We're in Samarkand, and it's hot.",

    expl ids.kc.be_negative "be-negative" "en"
      "*I'm **not** tired. He **isn't** at work.* To say no, stick *not* after *am, is* or *are*. Most people squeeze it into *isn't* and *aren't*. With *I* it's always *I'm not*, not *amn't*, however much that one seems to want to exist."
      "It isn't my phone. It's my brother's, and he wants it back." "We aren't late, the bus is early.",
    expl ids.kc.be_negative "be-negative" "ru"
      "*I'm **not** tired. He **isn't** at work.* Чтобы сказать «нет», приклейте *not* после *am, is* или *are*. Обычно его сжимают до *isn't* и *aren't*. С *I* говорим *I'm not*, а не *amn't*, хотя такая форма так и просится."
      "It isn't my phone. It's my brother's, and he wants it back." "We aren't late, the bus is early.",
    expl ids.kc.be_negative "be-negative" "uz"
      "*I'm **not** tired. He **isn't** at work.* «Yoʻq» demoqchi boʻlsangiz, *am, is* yoki *are* dan keyin *not* qoʻying. Odatda uni qisqartirib *isn't*, *aren't* deyishadi. *I* bilan *I'm not* deymiz, *amn't* emas, garchi u boʻlishi kerakdek tuyulsa ham."
      "It isn't my phone. It's my brother's, and he wants it back." "We aren't late, the bus is early.",

    expl ids.kc.be_questions "be-questions" "en"
      "*You are ready.* *Are you ready?* The two words just swapped places. Say *You are ready?* with a rising voice and people will understand, but you'll sound surprised. For an ordinary question, *Are* goes first. Answer with the same word: *Yes, I am.*"
      "Is your brother at school? No, he's at the football pitch." "Are you hungry? Always.",
    expl ids.kc.be_questions "be-questions" "ru"
      "*You are ready.* *Are you ready?* Два слова просто поменялись местами. Если спросить *You are ready?* с вопросительной интонацией, вас поймут, но прозвучит так, будто вы удивились. Для обычного вопроса *Are* выходит вперёд. Отвечать удобно тем же словом: *Yes, I am.*"
      "Is your brother at school? No, he's at the football pitch." "Are you hungry? Always.",
    expl ids.kc.be_questions "be-questions" "uz"
      "*You are ready.* *Are you ready?* Ikki soʻz shunchaki oʻrin almashdi. *You are ready?* deb ohang bilan soʻrasangiz ham tushunishadi, lekin xuddi hayron qolgandek eshitiladi. Oddiy savolda *Are* oldinga chiqadi. Javob ham shu soʻz bilan: *Yes, I am.*"
      "Is your brother at school? No, he's at the football pitch." "Are you hungry? Always.",

    expl ids.kc.there_is_are "there-is-are" "en"
      "*There **is** plov in the fridge.* The order is fixed: *there is*, then what, then where. More than one thing turns *is* into *are*: *There **are** two cats in the garden.* Starting with the place, the way many languages do, sounds odd in English."
      "There is a shop near my house, and it closes too early." "There are five books on my desk, and I'm reading one.",
    expl ids.kc.there_is_are "there-is-are" "ru"
      "*There **is** plov in the fridge.* Порядок всегда один: *there is*, потом что, потом где. Если вещей несколько, *is* меняется на *are*: *There **are** two cats in the garden.* Начинать с места, как мы привыкли («в холодильнике плов»), английский не любит."
      "There is a shop near my house, and it closes too early." "There are five books on my desk, and I'm reading one.",
    expl ids.kc.there_is_are "there-is-are" "uz"
      "*There **is** plov in the fridge.* Tartib doim bir xil: avval *there is*, keyin nima, keyin qayerda. Narsa bir nechta boʻlsa, *is* oʻrniga *are* keladi: *There **are** two cats in the garden.* Biz odatlangandek joydan boshlash («muzlatgichda palov bor») inglizchaga yoqmaydi."
      "There is a shop near my house, and it closes too early." "There are five books on my desk, and I'm reading one.",

    expl ids.kc.present_affirmative "present-affirmative" "en"
      "*I **drink** tea every morning. They **live** in Samarkand.* This tense is for things that happen regularly. With *I, you, we, they* you take the verb straight from the dictionary and add nothing."
      "We play football on Sundays, even in the rain." "You speak English better than you think.",
    expl ids.kc.present_affirmative "present-affirmative" "ru"
      "*I **drink** tea every morning. They **live** in Samarkand.* Это время для того, что происходит регулярно. С *I, you, we, they* глагол берём прямо из словаря и ничего к нему не добавляем."
      "We play football on Sundays, even in the rain." "You speak English better than you think.",
    expl ids.kc.present_affirmative "present-affirmative" "uz"
      "*I **drink** tea every morning. They **live** in Samarkand.* Bu zamon muntazam boʻladigan narsalar uchun. *I, you, we, they* bilan feʼlni lugʻatdan qanday boʻlsa, shundayligicha olamiz."
      "We play football on Sundays, even in the rain." "You speak English better than you think.",

    expl ids.kc.present_third_person "present-third-person" "en"
      "*He **works** in a bank. She **goes** to school.* With *he, she, it* the verb grows a little *-s* tail. People forget it all the time, and a native speaker hears the gap before you finish the sentence. After *ch, sh, s, x* and *o* the tail is longer: *watches, goes*."
      "My sister watches the same film every weekend." "The bus never comes on time.",
    expl ids.kc.present_third_person "present-third-person" "ru"
      "*He **works** in a bank. She **goes** to school.* С *he, she, it* у глагола вырастает хвостик *-s*. Его часто забывают, а собеседник слышит пропажу ещё до конца фразы. После *ch, sh, s, x* и *o* хвостик длиннее: *watches, goes*."
      "My sister watches the same film every weekend." "The bus never comes on time.",
    expl ids.kc.present_third_person "present-third-person" "uz"
      "*He **works** in a bank. She **goes** to school.* *He, she, it* bilan feʼlga *-s* dumchasi qoʻshiladi. Uni koʻpincha unutishadi, suhbatdosh esa buni gap tugamasdan eshitib qoladi. *ch, sh, s, x* va *o* dan keyin dumcha uzunroq: *watches, goes*."
      "My sister watches the same film every weekend." "The bus never comes on time.",

    expl ids.kc.present_negative "present-negative" "en"
      "*I **don't** like coffee. She **doesn't** live here.* *I, you, we, they* get *don't*; *he, she, it* get *doesn't*. The *-s* moves into *doesn't*, so the verb after it stays bare: *she doesn't live*, not *doesn't lives*."
      "My cat doesn't like Mondays. Nobody does." "We don't go to school on Sunday.",
    expl ids.kc.present_negative "present-negative" "ru"
      "*I **don't** like coffee. She **doesn't** live here.* С *I, you, we, they* ставим *don't*, с *he, she, it* ставим *doesn't*. *-s* уходит в *doesn't*, и глагол после него остаётся без окончания: *she doesn't live*, а не *doesn't lives*."
      "My cat doesn't like Mondays. Nobody does." "We don't go to school on Sunday.",
    expl ids.kc.present_negative "present-negative" "uz"
      "*I **don't** like coffee. She **doesn't** live here.* *I, you, we, they* bilan *don't*, *he, she, it* bilan *doesn't*. *-s* *doesn't* ga oʻtib ketadi, undan keyingi feʼl qoʻshimchasiz qoladi: *she doesn't live*, *doesn't lives* emas."
      "My cat doesn't like Mondays. Nobody does." "We don't go to school on Sunday.",

    expl ids.kc.present_questions "present-questions" "en"
      "*Do you like tea? Does she work here?* The question opens with a helper, *Do* or *Does*, then the person, then the bare verb. *Does* is greedy and keeps the *-s* for itself, so it's *Does he play?*, not *Does he plays?*: that one has an *-s* too many."
      "Does your brother ever wash the dishes?" "Do they live in Tashkent, or do they just visit a lot?",
    expl ids.kc.present_questions "present-questions" "ru"
      "*Do you like tea? Does she work here?* Вопрос открывает помощник *Do* или *Does*, потом идёт человек, потом голый глагол. *Does* жадный и забирает *-s* себе, поэтому *Does he play?*, а не *Does he plays?*: там одно *-s* лишнее."
      "Does your brother ever wash the dishes?" "Do they live in Tashkent, or do they just visit a lot?",
    expl ids.kc.present_questions "present-questions" "uz"
      "*Do you like tea? Does she work here?* Savolni yordamchi *Do* yoki *Does* boshlaydi, keyin kim, keyin yalangʻoch feʼl keladi. *Does* ochkoʻz, *-s* ni oʻziga oladi, shuning uchun *Does he play?* deymiz, *Does he plays?* emas: unda bitta *-s* ortiqcha."
      "Does your brother ever wash the dishes?" "Do they live in Tashkent, or do they just visit a lot?",

  ],
} | s.File
