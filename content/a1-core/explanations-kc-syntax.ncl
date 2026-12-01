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
      "*I am reading now. She is cooking dinner.* This is for what is happening right now, while you speak. It has two parts: *am/is/are* and the verb with *-ing*. Say *I am reading*, not *I reading*: without *am* the sentence has no verb."
      "They are playing outside, and it's getting dark." "It is raining again.",
    expl ids.kc.continuous_affirmative "continuous-affirmative" "ru"
      "*I am reading now. She is cooking dinner.* Это время для того, что происходит прямо сейчас, пока вы говорите. Оно собирается из двух частей: *am/is/are* и глагол с *-ing*. Говорим *I am reading*, а не *I reading*: без *am* у предложения пропадает глагол."
      "They are playing outside, and it's getting dark." "It is raining again.",
    expl ids.kc.continuous_affirmative "continuous-affirmative" "uz"
      "*I am reading now. She is cooking dinner.* Bu hozir, siz gapirayotgan paytda boʻlayotgan ish uchun. U ikki qismdan iborat: *am/is/are* va *-ing* li feʼl. *I am reading* deymiz, *I reading* emas: *am* siz gapda feʼl yoʻqoladi."
      "They are playing outside, and it's getting dark." "It is raining again.",

    expl ids.kc.continuous_questions "continuous-questions" "en"
      "*Are you listening? Is he working?* Same move as with plain *be*: *am/is/are* jumps to the front, and the *-ing* verb stays where it was. Parents tend to ask *Are you listening?* when they already know the answer."
      "Is she sleeping?" "Are they coming, or should we start without them?",
    expl ids.kc.continuous_questions "continuous-questions" "ru"
      "*Are you listening? Is he working?* Всё как с обычным *be*: *am/is/are* выходит вперёд, а глагол с *-ing* остаётся на месте. *Are you listening?* родители обычно спрашивают, когда ответ уже знают."
      "Is she sleeping?" "Are they coming, or should we start without them?",
    expl ids.kc.continuous_questions "continuous-questions" "uz"
      "*Are you listening? Is he working?* Oddiy *be* dagidek: *am/is/are* oldinga chiqadi, *-ing* li feʼl esa joyida qoladi. *Are you listening?* deb ota-onalar odatda javobni bilib turib soʻrashadi."
      "Is she sleeping?" "Are they coming, or should we start without them?",

    expl ids.kc.can_ability "can-ability" "en"
      "*I can swim. She can speak English.* *Can* is lazy and never changes, whoever the subject is. So *he can*, not *he cans*, and *Can he drive?*, not *Does he can drive?* After *can* comes the verb straight from the dictionary, without *to*."
      "They can help you." "My grandfather can drive, but he prefers to tell me how.",
    expl ids.kc.can_ability "can-ability" "ru"
      "*I can swim. She can speak English.* *Can* ленивый и не меняется ни с каким лицом. Поэтому *he can*, а не *he cans*, и *Can he drive?*, а не *Does he can drive?* После *can* идёт глагол из словаря, без *to*."
      "They can help you." "My grandfather can drive, but he prefers to tell me how.",
    expl ids.kc.can_ability "can-ability" "uz"
      "*I can swim. She can speak English.* *Can* dangasa, hech qaysi shaxs bilan oʻzgarmaydi. Shuning uchun *he can*, *he cans* emas, va *Can he drive?*, *Does he can drive?* emas. *Can* dan keyin feʼl lugʻatdagidek, *to* siz keladi."
      "They can help you." "My grandfather can drive, but he prefers to tell me how.",

    expl ids.kc.can_requests "can-requests" "en"
      "*Can I open the window?* asks for permission. *Can you help me?* asks someone to do something. After *can* the verb stays bare. Add *please* and your chances of a yes go up noticeably."
      "Can I have some water?" "Can you repeat that, a bit slower?",
    expl ids.kc.can_requests "can-requests" "ru"
      "*Can I open the window?* просит разрешения. *Can you help me?* просит что-то сделать. После *can* глагол снова без окончаний. Добавьте *please*, и шансы услышать «да» заметно растут."
      "Can I have some water?" "Can you repeat that, a bit slower?",
    expl ids.kc.can_requests "can-requests" "uz"
      "*Can I open the window?* ruxsat soʻraydi. *Can you help me?* biror ishni qilib berishni soʻraydi. *Can* dan keyin feʼl yana qoʻshimchasiz. *Please* qoʻshsangiz, «ha» eshitish ehtimoli ancha oshadi."
      "Can I have some water?" "Can you repeat that, a bit slower?",

    expl ids.kc.imperative "imperative" "en"
      "*Open the door. Sit down, please.* To ask or tell someone to do something, take the verb from the dictionary and say it, no *you* needed. To forbid, start with *Don't*: *Don't touch the wall*, especially when it's just been painted."
      "Turn left at the bakery." "Don't touch the wall, it's wet.",
    expl ids.kc.imperative "imperative" "ru"
      "*Open the door. Sit down, please.* Чтобы попросить или скомандовать, возьмите глагол из словаря и скажите его сразу, без *you*. Запрет начинается с *Don't*: *Don't touch the wall*, особенно если её только что покрасили."
      "Turn left at the bakery." "Don't touch the wall, it's wet.",
    expl ids.kc.imperative "imperative" "uz"
      "*Open the door. Sit down, please.* Iltimos qilish yoki buyruq berish uchun feʼlni lugʻatdan olib, darhol ayting, *you* kerak emas. Taqiq *Don't* bilan boshlanadi: *Don't touch the wall*, ayniqsa devor hozirgina boʻyalgan boʻlsa."
      "Turn left at the bakery." "Don't touch the wall, it's wet.",

    expl ids.kc.question_words "question-words" "en"
      "*Where do you live? What is your name?* The question word always comes first and says straight away what you want to find out. After it comes an ordinary question: *Where* + *do you live?*"
      "When does the lesson start?" "Who is your teacher this year?",
    expl ids.kc.question_words "question-words" "ru"
      "*Where do you live? What is your name?* Вопросительное слово всегда стоит первым и сразу говорит, что вы хотите узнать. За ним идёт обычный вопрос: *Where* + *do you live?*"
      "When does the lesson start?" "Who is your teacher this year?",
    expl ids.kc.question_words "question-words" "uz"
      "*Where do you live? What is your name?* Savol soʻzi doim birinchi turadi va nima bilmoqchi ekaningizni darhol aytadi. Undan keyin oddiy savol keladi: *Where* + *do you live?*"
      "When does the lesson start?" "Who is your teacher this year?",

  ],
} | s.File
