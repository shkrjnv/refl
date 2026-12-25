# CEFR A2 core, batch 3: explanations (docs/02, «Объяснение»).
# `short` says what to do, `why` says how it works. `l1_contrast` is written
# for each language, not translated.
let s = import "../lib/schema.ncl" in
let expl = fun kc_id name deep lang_code text ex rest =>
  {
    id = "expl.a2.%{name}.%{deep}.%{lang_code}",
    target = { kind = "kc", id = kc_id },
    depth = deep,
    lang = lang_code,
    body = text,
    examples = std.array.map (fun line => { text = line }) ex,
    review = { status = "draft" },
  }
  & rest
in
{
  explanations = [
    # be going to: plans
    expl
      "en.gram.future.going-to"
      "going-to"
      "short"
      "en"
      "*I'**m going to buy** a bike.* The decision is already made, but the bike is still in the shop. Three parts, always in this order: *am, is* or *are*, then *going to*, then the verb from the dictionary. We say the same when we see that something is coming: *That glass **is going to fall**!*"
      ["We're going to paint the kitchen this weekend.", "Be careful! That glass is going to fall."]
      {},
    expl
      "en.gram.future.going-to"
      "going-to"
      "short"
      "ru"
      "*I'**m going to buy** a bike.* Решение уже принято, а велосипед ещё в магазине. Частей три, всегда в этом порядке: *am, is* или *are*, потом *going to*, потом глагол из словаря. Так же говорят, когда видно, что сейчас что-то случится: *That glass **is going to fall**!*"
      ["We're going to paint the kitchen this weekend.", "Be careful! That glass is going to fall."]
      { l1_contrast = "Похоже на «собираюсь купить», но *am* пропускать нельзя: *I'm going to buy*. И говорят так не только о людях: по-русски стакан упасть не «собирается», а по-английски *it is going to fall*." },
    expl
      "en.gram.future.going-to"
      "going-to"
      "short"
      "uz"
      "*I'**m going to buy** a bike.* Qaror qilingan, velosiped esa hali doʻkonda. Uch qism bor, tartibi doim shunday: *am, is* yoki *are*, keyin *going to*, keyin lugʻatdagi feʼl. Biror narsa boʻlishi koʻrinib tursa ham shunday deymiz: *That glass **is going to fall**!*"
      ["We're going to paint the kitchen this weekend.", "Be careful! That glass is going to fall."]
      { l1_contrast = "Bu oʻzbekcha *-moqchi* ga yaqin: *sotib olmoqchiman*. Oʻzbekchada shaxsni qoʻshimcha bildiradi, inglizchada alohida soʻz kerak: *I **am** going to buy*. Stakan haqida *-moqchi* demaymiz, inglizchada esa *it is going to fall* deyiladi." },
    expl
      "en.gram.future.going-to"
      "going-to"
      "why"
      "en"
      "The words say it almost literally: I am on the way to doing it. Nobody has to walk anywhere, the way is in my head. That is why *be* is there: *I **am going*** is the *-ing* form you know, and *to buy* is where the road leads. So the question and the negative are the old ones too: ***Are** you going to buy it? I'm **not** going to buy it*, with no *do*. The black sky works the same way. The rain has started its way to us, and we can already see it."
      []
      {},
    expl
      "en.gram.future.going-to"
      "going-to"
      "why"
      "ru"
      "Слова говорят это почти буквально: я на пути к делу. Идти никуда не нужно, путь у меня в голове. Поэтому здесь и стоит *be*: *I **am going*** — знакомая форма на *-ing*, а *to buy* — то, куда ведёт дорога. Значит, и вопрос с отрицанием знакомые: ***Are** you going to buy it? I'm **not** going to buy it*, без *do*. С чёрным небом то же самое. Дождь уже в пути, и мы его видим."
      []
      {},
    expl
      "en.gram.future.going-to"
      "going-to"
      "why"
      "uz"
      "Soʻzlar buni deyarli aynan aytadi: men shu ishga qarab yoʻldaman. Hech qayoqqa yurish shart emas, yoʻl xayolimda. Shuning uchun bu yerda *be* bor: *I **am going*** — tanish *-ing* shakli, *to buy* esa yoʻl olib boradigan joy. Demak, savol va inkor ham tanish: ***Are** you going to buy it? I'm **not** going to buy it*, *do* kerak emas. Qora osmon bilan ham shunday. Yomgʻir yoʻlga chiqqan, biz uni koʻryapmiz."
      []
      {},
    # will: deciding, promising, predicting
    expl
      "en.gram.future.will"
      "will"
      "short"
      "en"
      "*The phone's ringing. — I'**ll answer** it.* I decided this just now, while you were speaking. *Will* is for such decisions, for offers and promises, and for what we think about the future: *I think it **will be** hot.* One form for everybody, then the verb from the dictionary. *Will not* becomes *won't*."
      ["That box is heavy. I'll help you.", "I think she'll like this book."]
      {},
    expl
      "en.gram.future.will"
      "will"
      "short"
      "ru"
      "*The phone's ringing. — I'**ll answer** it.* Я решил это только что, пока вы говорили. *Will* нужно для таких решений, для предложений помощи и обещаний и для того, что мы думаем о будущем: *I think it **will be** hot.* Форма одна для всех, дальше глагол из словаря. *Will not* превращается в *won't*."
      ["That box is heavy. I'll help you.", "I think she'll like this book."]
      { l1_contrast = "По-русски «я отвечу», «я открою» — одно слово, и *will* легко забыть. *I answer* звучит как «я отвечаю вообще». Нужно *I'll answer*." },
    expl
      "en.gram.future.will"
      "will"
      "short"
      "uz"
      "*The phone's ringing. — I'**ll answer** it.* Buni hozirgina, siz gapirayotganda hal qildim. *Will* shunday qarorlar, yordam taklifi va vaʼdalar, hamda kelajak haqidagi fikrimiz uchun: *I think it **will be** hot.* Hammaga bitta shakl, keyin lugʻatdagi feʼl. *Will not* oʻrnida *won't* deyiladi."
      ["That box is heavy. I'll help you.", "I think she'll like this book."]
      { l1_contrast = "Oʻzbekchada *ochaman* ham odat, ham kelajak: *har kuni ochaman*, *hozir ochaman*. Inglizchada ular ikki xil: *I open* va *I'll open*." },
    expl
      "en.gram.future.will"
      "will"
      "why"
      "en"
      "*Will* once meant *want*, and there is still some of that in it. When I say *I'**ll** carry it*, I am not describing the future, I am giving you my will to do it. That is why offers and promises live here. The car can have a will too: *It **won't** start*, and we feel that it refuses. As a helper *will* behaves like *can*: no *-s*, no *to*, no *do*. *She **can** come, she **will** come. **Can** she? **Will** she?*"
      []
      {},
    expl
      "en.gram.future.will"
      "will"
      "why"
      "ru"
      "Когда-то *will* значило «хотеть», и след этого остался. Говоря *I'**ll** carry it*, я не описываю будущее, а отдаю вам свою готовность. Поэтому здесь живут предложения помощи и обещания. Воля бывает и у машины: *It **won't** start*, и кажется, что она отказывается. Как помощник *will* ведёт себя так же, как *can*: без *-s*, без *to*, без *do*. *She **can** come, she **will** come. **Can** she? **Will** she?*"
      []
      {},
    expl
      "en.gram.future.will"
      "will"
      "why"
      "uz"
      "Bir vaqtlar *will* *xohlamoq* degan maʼnoni bergan, uning izi hozir ham bor. *I'**ll** carry it* deganda kelajakni tasvirlamayman, sizga tayyorligimni bildiraman. Shuning uchun yordam taklifi va vaʼdalar shu yerda. Mashinaning ham *xohishi* boʻladi: *It **won't** start*, goʻyo u bosh tortyapti. Yordamchi sifatida *will* xuddi *can* kabi: *-s* ham, *to* ham, *do* ham yoʻq. *She **can** come, she **will** come. **Can** she? **Will** she?*"
      []
      {},
    # will or going to
    expl
      "en.gram.future.will-vs-going-to"
      "will-going-to"
      "short"
      "en"
      "*We have no bread. — Oh! I'**ll go** and get some.* The idea came this second. *We have no bread. — I know, I'**m going to get** some.* The idea was there before you spoke. Ask yourself: when did the person decide? Now, so *will*. Earlier, so *going to*."
      ["We have no bread. — I'll get some.", "I know. I'm going to get some after lunch."]
      {},
    expl
      "en.gram.future.will-vs-going-to"
      "will-going-to"
      "short"
      "ru"
      "*We have no bread. — Oh! I'**ll go** and get some.* Мысль пришла в эту секунду. *We have no bread. — I know, I'**m going to get** some.* Мысль была ещё до ваших слов. Спросите себя: когда человек решил? Сейчас — *will*. Раньше — *going to*."
      ["We have no bread. — I'll get some.", "I know. I'm going to get some after lunch."]
      { l1_contrast = "По-русски «я куплю хлеба» годится в обоих случаях. Разницу слышно, если добавить слово: «тогда куплю» — *I'll buy*, «я как раз собираюсь купить» — *I'm going to buy*." },
    expl
      "en.gram.future.will-vs-going-to"
      "will-going-to"
      "short"
      "uz"
      "*We have no bread. — Oh! I'**ll go** and get some.* Fikr shu soniyada keldi. *We have no bread. — I know, I'**m going to get** some.* Fikr siz gapirishdan oldin bor edi. Oʻzingizdan soʻrang: odam qachon qaror qildi? Hozir boʻlsa, *will*. Oldinroq boʻlsa, *going to*."
      ["We have no bread. — I'll get some.", "I know. I'm going to get some after lunch."]
      { l1_contrast = "Oʻzbekchada farqni qoʻshimcha beradi: *unda olaman* — *I'll buy*, *olmoqchiman* — *I'm going to buy*." },
    expl
      "en.gram.future.will-vs-going-to"
      "will-going-to"
      "why"
      "en"
      "The action is the same, only the moment of the decision moves. Listen to what each answer tells the other person. *I'll call her* means *thank you for telling me*. *I'm going to call her* means *I haven't forgotten*. Say *I'm going to help you* to someone who has just dropped their bags, and it sounds as if you had planned it. When nobody decides anything and we only guess, the two are close: *I think it **will be** nice* and *I think it **is going to be** nice* are both fine."
      []
      {},
    expl
      "en.gram.future.will-vs-going-to"
      "will-going-to"
      "why"
      "ru"
      "Действие одно и то же, сдвигается только момент решения. Послушайте, что каждый ответ говорит собеседнику. *I'll call her* — «спасибо, что сказали». *I'm going to call her* — «я помню». Скажите *I'm going to help you* тому, кто только что уронил сумки, и выйдет, будто вы это заранее задумали. Когда никто ничего не решает, а мы только предполагаем, разницы почти нет: *I think it **will be** nice* и *I think it **is going to be** nice* одинаково хороши."
      []
      {},
    expl
      "en.gram.future.will-vs-going-to"
      "will-going-to"
      "why"
      "uz"
      "Ish bitta, faqat qaror qilingan payt suriladi. Har bir javob suhbatdoshga nima deyishini eshiting. *I'll call her* — *aytganingiz uchun rahmat*. *I'm going to call her* — *esimda bor*. Sumkasini hozirgina tushirib yuborgan odamga *I'm going to help you* desangiz, buni oldindan rejalagandek chiqadi. Hech kim qaror qilmasa, faqat taxmin qilsak, farq deyarli yoʻq: *I think it **will be** nice* ham, *I think it **is going to be** nice* ham toʻgʻri."
      []
      {},
    # I'm meeting her tomorrow: arrangements
    expl
      "en.gram.future.present-continuous"
      "future-continuous-plans"
      "short"
      "en"
      "*I'**m meeting** Anna tomorrow at six.* The form is the one for *now*, but *tomorrow* moves it into the future. We use it for what is already arranged: Anna knows, the time is fixed. What nobody can arrange doesn't fit here: *It **will rain** tomorrow*."
      ["I'm meeting Aziz at six.", "What are you doing on Sunday?"]
      {},
    expl
      "en.gram.future.present-continuous"
      "future-continuous-plans"
      "short"
      "ru"
      "*I'**m meeting** Anna tomorrow at six.* Форма та же, что для «сейчас», но *tomorrow* переносит её в будущее. Так говорят о том, о чём уже договорились: Анна знает, время назначено. То, о чём договориться нельзя, сюда не подходит: *It **will rain** tomorrow*."
      ["I'm meeting Aziz at six.", "What are you doing on Sunday?"]
      { l1_contrast = "По-русски тоже говорят «завтра встречаюсь с Анной» настоящим временем. Только в английском нужна форма с *-ing*: *I'm meeting*, а не *I meet*." },
    expl
      "en.gram.future.present-continuous"
      "future-continuous-plans"
      "short"
      "uz"
      "*I'**m meeting** Anna tomorrow at six.* Shakl *hozir* uchun boʻlgan shaklning oʻzi, lekin *tomorrow* uni kelajakka oʻtkazadi. Kelishib qoʻyilgan ish haqida shunday deymiz: Anna biladi, vaqt belgilangan. Kelishib boʻlmaydigan narsa bu yerga toʻgʻri kelmaydi: *It **will rain** tomorrow*."
      ["I'm meeting Aziz at six.", "What are you doing on Sunday?"]
      { l1_contrast = "Oʻzbekchada *ertaga uchrashaman* yoki *ertaga ketyapman* deymiz. Inglizchada kelishuv uchun ikkinchisiga oʻxshash shakl kerak: *I'm meeting*, *I'm leaving*." },
    expl
      "en.gram.future.present-continuous"
      "future-continuous-plans"
      "why"
      "en"
      "Why a form for *now*? Because the arrangement exists now. The table is booked, the ticket is in my bag, my friend is waiting for the day. The meeting is tomorrow, but its beginning is already here. Compare: *I'**m going to** see a dentist* is a decision, perhaps I haven't phoned yet. *I'**m seeing** the dentist on Tuesday* means that I have a time. That is why weather and exam results don't take this form. Nobody can phone the rain and fix a time."
      []
      {},
    expl
      "en.gram.future.present-continuous"
      "future-continuous-plans"
      "why"
      "ru"
      "Почему форма для «сейчас»? Потому что договорённость есть уже сейчас. Столик заказан, билет в сумке, друг ждёт этого дня. Встреча завтра, но её начало уже здесь. Сравните: *I'**m going to** see a dentist* — решение, может быть, я ещё и не звонил. *I'**m seeing** the dentist on Tuesday* — я записан. Поэтому о погоде и результатах экзамена так не говорят. Дождю нельзя позвонить и назначить время."
      []
      {},
    expl
      "en.gram.future.present-continuous"
      "future-continuous-plans"
      "why"
      "uz"
      "Nega *hozir* uchun boʻlgan shakl? Chunki kelishuv hozir bor. Stol band qilingan, chipta sumkada, doʻstim shu kunni kutyapti. Uchrashuv ertaga, lekin uning boshi shu yerda. Solishtiring: *I'**m going to** see a dentist* — qaror, balki hali qoʻngʻiroq ham qilmagandirman. *I'**m seeing** the dentist on Tuesday* — yozilib qoʻyganman. Shuning uchun ob-havo va imtihon natijasi haqida bunday demaymiz. Yomgʻirga qoʻngʻiroq qilib, vaqt belgilab boʻlmaydi."
      []
      {},
    # when I come, if it rains: no will
    expl
      "en.gram.future.time-clause"
      "time-clause"
      "short"
      "en"
      "*I'**ll call** you when I **get** home.* Both things are in the future, but *will* comes only once. After *when, before, after, until* and *if* the verb is in the present. The other part keeps *will*. You can start with either part: *If it **rains**, we'**ll stay** at home.*"
      ["I'll call you when I get home.", "If it rains, we'll stay at home."]
      {},
    expl
      "en.gram.future.time-clause"
      "time-clause"
      "short"
      "ru"
      "*I'**ll call** you when I **get** home.* Оба события в будущем, но *will* звучит один раз. После *when, before, after, until* и *if* глагол стоит в настоящем. *Will* остаётся в другой части. Начать можно с любой: *If it **rains**, we'**ll stay** at home.*"
      ["I'll call you when I get home.", "If it rains, we'll stay at home."]
      { l1_contrast = "По-русски будущее стоит в обеих частях: «позвоню, когда приду», «если пойдёт дождь, останемся». В английском во второй части настоящее: *when I get home*, *if it rains*." },
    expl
      "en.gram.future.time-clause"
      "time-clause"
      "short"
      "uz"
      "*I'**ll call** you when I **get** home.* Ikkala ish ham kelajakda, lekin *will* bir marta aytiladi. *When, before, after, until* va *if* dan keyin feʼl hozirgi zamonda turadi. *Will* ikkinchi qismda qoladi. Istalgan qismdan boshlash mumkin: *If it **rains**, we'**ll stay** at home.*"
      ["I'll call you when I get home.", "If it rains, we'll stay at home."]
      { l1_contrast = "Oʻzbekchada ham shart qismida kelajak yoʻq: *yomgʻir yogʻsa, uyda qolamiz*, *uyga borganimda qoʻngʻiroq qilaman*. *-sa* va *-ganda* oʻrnida inglizchada hozirgi zamon turadi: *if it rains*, *when I get home*." },
    expl
      "en.gram.future.time-clause"
      "time-clause"
      "why"
      "en"
      "One part of the sentence makes the statement: *I'll call you*. The other only sets the condition or the moment: *when I get home*. I am not promising to get home, I take it as a fact and hang my promise on it. So *will* stands where the promise is. The test is to say each part alone. *I'll call you* is news. *When I get home* is not a sentence at all, just a label on the time. But when *when* asks a question, it isn't a label, and *will* comes back: ***When will** you get home?*"
      []
      {},
    expl
      "en.gram.future.time-clause"
      "time-clause"
      "why"
      "ru"
      "Одна часть фразы что-то сообщает: *I'll call you*. Другая только называет условие или момент: *when I get home*. Я не обещаю прийти домой, я беру это как факт и вешаю на него обещание. Поэтому *will* стоит там, где обещание. Проверка: скажите каждую часть отдельно. *I'll call you* — новость. *When I get home* — вообще не фраза, а ярлык со временем. Но если *when* задаёт вопрос, это уже не ярлык, и *will* возвращается: ***When will** you get home?*"
      []
      {},
    expl
      "en.gram.future.time-clause"
      "time-clause"
      "why"
      "uz"
      "Gapning bir qismi xabar beradi: *I'll call you*. Ikkinchisi faqat shart yoki paytni aytadi: *when I get home*. Men uyga borishni vaʼda qilmayapman, buni fakt deb olib, vaʼdamni unga ilyapman. Shuning uchun *will* vaʼda turgan joyda. Tekshirish: har bir qismni alohida ayting. *I'll call you* — xabar. *When I get home* — gap ham emas, vaqt yozilgan yorliq. Lekin *when* savol bersa, u yorliq emas va *will* qaytadi: ***When will** you get home?*"
      []
      {},
  ],
} | s.File
