# CEFR A2 core, batch 6: explanations (docs/02, «Объяснение»).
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
    # third form of the verb: written, gone
    expl
      "en.gram.perfect.participle"
      "perfect-participle"
      "short"
      "en"
      "*They **went** home. They have **gone** home.* A verb has three forms. The third one comes after *have* and *has*. With most verbs it is the same as the second: *cooked – cooked, bought – bought*. Some have their own: *go – went – **gone**, see – saw – **seen**, write – wrote – **written***."
      ["Somebody has eaten my sandwich.", "I've lost my gloves."]
      {},
    expl
      "en.gram.perfect.participle"
      "perfect-participle"
      "short"
      "ru"
      "*They **went** home. They have **gone** home.* У глагола три формы. Третья идёт после *have* и *has*. У большинства она совпадает со второй: *cooked – cooked, bought – bought*. У некоторых своя: *go – went – **gone**, see – saw – **seen**, write – wrote – **written***."
      ["Somebody has eaten my sandwich.", "I've lost my gloves."]
      { l1_contrast = "Третья форма похожа на «написанный», «сломанный», отсюда и окончание *-en*: *written, broken*. Но вместе с *have* она значит действие: «я написал»." },
    expl
      "en.gram.perfect.participle"
      "perfect-participle"
      "short"
      "uz"
      "*They **went** home. They have **gone** home.* Feʼlning uchta shakli bor. Uchinchisi *have* va *has* dan keyin keladi. Koʻpchiligida u ikkinchisi bilan bir xil: *cooked – cooked, bought – bought*. Baʼzilarining oʻziniki bor: *go – went – **gone**, see – saw – **seen**, write – wrote – **written***."
      ["Somebody has eaten my sandwich.", "I've lost my gloves."]
      { l1_contrast = "Oʻzbekchada *-gan* bor: *yozgan, singan*. Uchinchi shakl shunga oʻxshaydi: *have **written*** — *yozganman*. Faqat inglizchada oldida *have* ham kerak." },
    expl
      "en.gram.perfect.participle"
      "perfect-participle"
      "why"
      "en"
      "The irregular verbs look like chaos, but they fall into families. *Sing – sang – **sung**, drink – drank – **drunk**, swim – swam – **swum***: the vowel goes i, a, u. *Break – broke – **broken**, speak – spoke – **spoken**, choose – chose – **chosen***: the third is the second plus *-n*. *Cut, put, cost* don't change at all. Learn a family together, not a list by alphabet. The third form is worth the work: it is needed for *have done*, and later for the passive, *it was **written***."
      []
      {},
    expl
      "en.gram.perfect.participle"
      "perfect-participle"
      "why"
      "ru"
      "Неправильные глаголы кажутся хаосом, но они ходят семьями. *Sing – sang – **sung**, drink – drank – **drunk**, swim – swam – **swum***: гласная идёт i, a, u. *Break – broke – **broken**, speak – spoke – **spoken**, choose – chose – **chosen***: третья — это вторая плюс *-n*. *Cut, put, cost* не меняются совсем. Учите семью целиком, а не список по алфавиту. Третья форма стоит труда: она нужна для *have done*, а потом и для пассива, *it was **written***."
      []
      {},
    expl
      "en.gram.perfect.participle"
      "perfect-participle"
      "why"
      "uz"
      "Notoʻgʻri feʼllar tartibsiz koʻrinadi, lekin ular oila-oila. *Sing – sang – **sung**, drink – drank – **drunk**, swim – swam – **swum***: unli i, a, u boʻlib boradi. *Break – broke – **broken**, speak – spoke – **spoken**, choose – chose – **chosen***: uchinchisi ikkinchisiga *-n* qoʻshilgani. *Cut, put, cost* umuman oʻzgarmaydi. Alifbo boʻyicha roʻyxatni emas, oilani birga oʻrganing. Uchinchi shakl mehnatga arziydi: u *have done* uchun, keyin esa majhul nisbat uchun ham kerak: *it was **written***."
      []
      {},
    # present perfect: опыт, ever и never
    expl
      "en.gram.perfect.experience"
      "perfect-experience"
      "short"
      "en"
      "*I **have been** to Bukhara twice.* It happened at some time in my life, and we don't say when. The form is *have* or *has* and the third form. ***Have** you **ever** eaten sushi?* — at any time. *No, I **have never** eaten it.* — not once."
      ["Have you ever ridden a camel?", "I've never been to Paris."]
      {},
    expl
      "en.gram.perfect.experience"
      "perfect-experience"
      "short"
      "ru"
      "*I **have been** to Bukhara twice.* Это было когда-то в моей жизни, а когда, мы не говорим. Форма: *have* или *has* и третья форма. ***Have** you **ever** eaten sushi?* — хоть раз. *No, I **have never** eaten it.* — ни разу."
      ["Have you ever ridden a camel?", "I've never been to Paris."]
      { l1_contrast = "«Я был в Бухаре» — и *I was in Bukhara*, и *I have been to Bukhara*. Если важно, что это есть в моём опыте, а не когда это было, берём *have been to*. И двух отрицаний нет: «никогда не был» — *have never been*." },
    expl
      "en.gram.perfect.experience"
      "perfect-experience"
      "short"
      "uz"
      "*I **have been** to Bukhara twice.* Bu hayotimda qachondir boʻlgan, qachonligini aytmaymiz. Shakli: *have* yoki *has* va uchinchi shakl. ***Have** you **ever** eaten sushi?* — biror marta. *No, I **have never** eaten it.* — bir marta ham."
      ["Have you ever ridden a camel?", "I've never been to Paris."]
      { l1_contrast = "*Borganman, koʻrganman, yeb koʻrganman*: oʻzbekchadagi *-ganman* aynan shu maʼnoni beradi: *I have been, I have seen*. *Hech qachon bormaganman* da inkor ikkita, inglizchada bitta: *I have **never** been*." },
    expl
      "en.gram.perfect.experience"
      "perfect-experience"
      "why"
      "en"
      "Think of your life as a bag. *I **have been** to Bukhara* means that this trip is in my bag now. That is why the verb is *have*, a present word: the experience is with me today. When somebody asks *When?*, we open the bag and tell the story, and the story goes in the past simple: *I **went** there in 2022.* *Been* and *gone* are different too. *She has **been** to Istanbul*: she went and came back. *She has **gone** to Istanbul*: she is there now."
      []
      {},
    expl
      "en.gram.perfect.experience"
      "perfect-experience"
      "why"
      "ru"
      "Представьте, что жизнь — это сумка. *I **have been** to Bukhara* значит, что поездка сейчас лежит в моей сумке. Поэтому глагол здесь *have*, слово настоящего времени: опыт со мной сегодня. Спросят *When?* — мы открываем сумку и рассказываем, а рассказ идёт в прошедшем: *I **went** there in 2022.* *Been* и *gone* тоже различаются. *She has **been** to Istanbul*: съездила и вернулась. *She has **gone** to Istanbul*: она сейчас там."
      []
      {},
    expl
      "en.gram.perfect.experience"
      "perfect-experience"
      "why"
      "uz"
      "Hayotni sumka deb tasavvur qiling. *I **have been** to Bukhara* — bu safar hozir sumkamda turibdi degani. Shuning uchun feʼl *have*, hozirgi zamon soʻzi: tajriba bugun men bilan. *When?* deb soʻrashsa, sumkani ochib hikoya qilamiz, hikoya esa oʻtgan zamonda: *I **went** there in 2022.* *Been* va *gone* ham farq qiladi. *She has **been** to Istanbul*: borib qaytgan. *She has **gone** to Istanbul*: hozir oʻsha yerda."
      []
      {},
    # just, already, yet: результат сейчас
    expl
      "en.gram.perfect.result"
      "perfect-result"
      "short"
      "en"
      "*Don't cook. I **have already made** dinner.* It is done, and dinner is on the table now. *I **have just** made it* — a minute ago. *Just* and *already* stand after *have*. *Yet* goes to the end, with *not* or in a question: *I haven't eaten **yet**. Have you finished **yet**?*"
      ["I've already done the shopping.", "The film hasn't started yet."]
      {},
    expl
      "en.gram.perfect.result"
      "perfect-result"
      "short"
      "ru"
      "*Don't cook. I **have already made** dinner.* Дело сделано, и ужин сейчас на столе. *I **have just** made it* — минуту назад. *Just* и *already* стоят после *have*. *Yet* уходит в конец, вместе с *not* или в вопросе: *I haven't eaten **yet**. Have you finished **yet**?*"
      ["I've already done the shopping.", "The film hasn't started yet."]
      { l1_contrast = "«Уже» — *already*, «ещё не» — *not … yet*, «только что» — *just*. «Ещё» здесь не *still* и не *more*: «ещё не готово» — *It isn't ready **yet***." },
    expl
      "en.gram.perfect.result"
      "perfect-result"
      "short"
      "uz"
      "*Don't cook. I **have already made** dinner.* Ish bajarilgan, ovqat hozir stolda. *I **have just** made it* — bir daqiqa oldin. *Just* va *already* *have* dan keyin turadi. *Yet* oxiriga oʻtadi, *not* bilan yoki savolda: *I haven't eaten **yet**. Have you finished **yet**?*"
      ["I've already done the shopping.", "The film hasn't started yet."]
      { l1_contrast = "*Allaqachon* — *already*, *hali … emas* — *not … yet*, *hozirgina* — *just*. *Hali* oʻzbekchada feʼldan oldin turadi, *yet* esa gap oxirida." },
    expl
      "en.gram.perfect.result"
      "perfect-result"
      "why"
      "en"
      "*I **lost** my key* tells a story about the past. Maybe I found it an hour later. *I **have lost** my key* tells about now: I'm standing at the door, and I can't get in. The action is finished, but its result is here. *Already* means earlier than you thought. *Yet* means that we are still waiting for it. In America people often use the past simple with these words: *I already ate. Did you eat yet?* You will hear it in films, and it isn't a mistake there."
      []
      {},
    expl
      "en.gram.perfect.result"
      "perfect-result"
      "why"
      "ru"
      "*I **lost** my key* — рассказ о прошлом: может, я нашёл его через час. *I **have lost** my key* — о том, что сейчас: я стою у двери и не могу войти. Действие закончилось, а результат здесь. *Already* — раньше, чем вы думали. *Yet* — этого ещё ждут. В Америке с этими словами часто берут прошедшее: *I already ate. Did you eat yet?* Вы услышите это в фильмах, и там это не ошибка."
      []
      {},
    expl
      "en.gram.perfect.result"
      "perfect-result"
      "why"
      "uz"
      "*I **lost** my key* — oʻtmish haqida hikoya: balki bir soatdan keyin topgandirman. *I **have lost** my key* — hozir haqida: eshik oldida turibman, kira olmayapman. Harakat tugagan, natijasi esa shu yerda. *Already* — siz oʻylagandan oldinroq. *Yet* — buni hali kutishyapti. Amerikada bu soʻzlar bilan koʻpincha oʻtgan zamon ishlatiladi: *I already ate. Did you eat yet?* Buni filmlarda eshitasiz, u yerda bu xato emas."
      []
      {},
    # for и since: сколько уже длится
    expl
      "en.gram.perfect.for-since"
      "for-since"
      "short"
      "en"
      "*I **have known** Aziz **for** six years. I **have known** him **since** 2020.* We met in the past and are friends now. The verb is *have* and the third form, not *I know*. *For* counts how long: *for a week, for ten minutes*. *Since* shows the start: *since Monday, since June*."
      ["We've lived here for ten years.", "I've known him since 2019."]
      {},
    expl
      "en.gram.perfect.for-since"
      "for-since"
      "short"
      "ru"
      "*I **have known** Aziz **for** six years. I **have known** him **since** 2020.* Познакомились в прошлом, дружим и сейчас. Глагол — *have* и третья форма, а не *I know*. *For* считает, сколько: *for a week, for ten minutes*. *Since* показывает начало: *since Monday, since June*."
      ["We've lived here for ten years.", "I've known him since 2019."]
      { l1_contrast = "«Я живу здесь пять лет», «я знаю его с 2020 года»: по-русски настоящее. В английском — *have lived, have known*. «Пять лет» — *for*, «с 2020 года» — *since*." },
    expl
      "en.gram.perfect.for-since"
      "for-since"
      "short"
      "uz"
      "*I **have known** Aziz **for** six years. I **have known** him **since** 2020.* Oʻtmishda tanishganmiz, hozir ham doʻstmiz. Feʼl *have* va uchinchi shakl, *I know* emas. *For* qancha vaqtligini sanaydi: *for a week, for ten minutes*. *Since* boshlanishini koʻrsatadi: *since Monday, since June*."
      ["We've lived here for ten years.", "I've known him since 2019."]
      { l1_contrast = "*2020-yildan beri yashayman, besh yildan beri yashayman*: oʻzbekchada ikkalasida ham *-dan beri* va hozirgi zamon. Inglizchada boshlanish uchun *since*, davomiylik uchun *for*, feʼl esa *have lived*." },
    expl
      "en.gram.perfect.for-since"
      "for-since"
      "why"
      "en"
      "Imagine a line from the past to now. *Since* puts a finger on the point where the line starts. *For* measures the line. English sees that the line touches the past, so the plain present isn't enough: *I live here* says nothing about the past. And the line reaches today, so the past simple isn't right either: *I **lived** there for ten years* means that I don't live there any more. *How long* asks about the same line: *How long **have** you **known** her?* *For* can be left out: *I've been here two hours.*"
      []
      {},
    expl
      "en.gram.perfect.for-since"
      "for-since"
      "why"
      "ru"
      "Представьте линию из прошлого до сегодня. *Since* ставит палец на точку, где линия начинается. *For* измеряет её длину. Английский видит, что линия задевает прошлое, и простого настоящего мало: *I live here* о прошлом молчит. Но линия доходит до сегодня, поэтому и прошедшее не годится: *I **lived** there for ten years* значит, что я там больше не живу. *How long* спрашивает о той же линии: *How long **have** you **known** her?* А *for* можно опустить: *I've been here two hours.*"
      []
      {},
    expl
      "en.gram.perfect.for-since"
      "for-since"
      "why"
      "uz"
      "Oʻtmishdan bugungacha chizilgan chiziqni tasavvur qiling. *Since* chiziq boshlangan nuqtaga barmoq qoʻyadi. *For* uning uzunligini oʻlchaydi. Ingliz tili chiziq oʻtmishga tegishini koʻradi, shuning uchun oddiy hozirgi zamon yetmaydi: *I live here* oʻtmish haqida hech narsa demaydi. Lekin chiziq bugungacha yetadi, demak, oʻtgan zamon ham toʻgʻri kelmaydi: *I **lived** there for ten years* — endi u yerda yashamayman. *How long* ham shu chiziq haqida soʻraydi: *How long **have** you **known** her?* *For* ni tushirib qoldirsa boʻladi: *I've been here two hours.*"
      []
      {},
    # present perfect или past simple
    expl
      "en.gram.perfect.or-past"
      "perfect-or-past"
      "short"
      "en"
      "*I**'ve seen** this film. I **saw** it last week.* First we say that it is so, without a time. Then we say when, and the verb goes into the past simple. *Yesterday, last week, in 2015, two days ago, when I was ten*: the time is over, so no *have*. *When* also asks with *did*: *When **did** you see it?*"
      ["I've been to Khiva. I went there last spring.", "When did you buy it?"]
      {},
    expl
      "en.gram.perfect.or-past"
      "perfect-or-past"
      "short"
      "ru"
      "*I**'ve seen** this film. I **saw** it last week.* Сначала говорим, что это было, без времени. Потом говорим когда, и глагол уходит в прошедшее. *Yesterday, last week, in 2015, two days ago, when I was ten*: это время закончилось, поэтому без *have*. *When* тоже спрашивает с *did*: *When **did** you see it?*"
      ["I've been to Khiva. I went there last spring.", "When did you buy it?"]
      { l1_contrast = "По-русски и «я видел этот фильм», и «я видел его вчера» — одно прошедшее. В английском слово «вчера» меняет глагол: *have seen*, но *saw yesterday*." },
    expl
      "en.gram.perfect.or-past"
      "perfect-or-past"
      "short"
      "uz"
      "*I**'ve seen** this film. I **saw** it last week.* Avval boʻlganini aytamiz, vaqtini aytmaymiz. Keyin qachonligini aytamiz va feʼl oʻtgan zamonga oʻtadi. *Yesterday, last week, in 2015, two days ago, when I was ten*: bu vaqt tugagan, shuning uchun *have* yoʻq. *When* ham *did* bilan soʻraydi: *When **did** you see it?*"
      ["I've been to Khiva. I went there last spring.", "When did you buy it?"]
      { l1_contrast = "*Koʻrganman* va *koʻrdim* orasidagi farq yordam beradi: *Bu filmni koʻrganman* — *I have seen*, *kecha koʻrdim* — *I saw yesterday*." },
    expl
      "en.gram.perfect.or-past"
      "perfect-or-past"
      "why"
      "en"
      "*Have seen* is a present tense, although it speaks about something that happened. It looks from today: what do I have now? *Yesterday* looks at a closed day. Put them together, and the sentence looks in two directions at once: that is why *I have seen him yesterday* sounds broken. Words like *today* and *this week* are open, so both can work: *I've drunk three coffees today*, the day isn't over. A talk often starts with the present perfect and goes on in the past: *I've broken my arm. — How **did** you **do** it? — I **fell** off my bike.*"
      []
      {},
    expl
      "en.gram.perfect.or-past"
      "perfect-or-past"
      "why"
      "ru"
      "*Have seen* — настоящее время, хотя говорит о том, что случилось. Оно смотрит из сегодня: что у меня есть сейчас? *Yesterday* смотрит на закрытый день. Поставьте их рядом, и фраза смотрит сразу в две стороны: потому *I have seen him yesterday* и звучит сломанно. Слова *today* и *this week* ещё открыты, с ними бывает и то и другое: *I've drunk three coffees today*, день не кончился. Разговор часто начинается с *present perfect*, а дальше идёт в прошедшем: *I've broken my arm. — How **did** you **do** it? — I **fell** off my bike.*"
      []
      {},
    expl
      "en.gram.perfect.or-past"
      "perfect-or-past"
      "why"
      "uz"
      "*Have seen* — hozirgi zamon, garchi boʻlib oʻtgan narsa haqida gapirsa ham. U bugundan qaraydi: hozir menda nima bor? *Yesterday* esa yopilgan kunga qaraydi. Yonma-yon qoʻysangiz, gap birdaniga ikki tomonga qaraydi: shuning uchun *I have seen him yesterday* notoʻgʻri eshitiladi. *Today* va *this week* hali ochiq, ular bilan ikkalasi ham boʻladi: *I've drunk three coffees today*, kun tugamagan. Suhbat koʻpincha *present perfect* bilan boshlanib, keyin oʻtgan zamonda davom etadi: *I've broken my arm. — How **did** you **do** it? — I **fell** off my bike.*"
      []
      {},
    # have been doing: сколько уже делаю
    expl
      "en.gram.perfect.continuous"
      "perfect-continuous"
      "short"
      "en"
      "*It started to rain at six. It's nine, and it **has been raining** for three hours.* The action began earlier and goes on now. We need three parts: *have* or *has*, *been* and *-ing*. *It **is raining*** tells about now, and with *for three hours* that isn't enough."
      ["I've been waiting for an hour.", "It's been raining since morning."]
      {},
    expl
      "en.gram.perfect.continuous"
      "perfect-continuous"
      "short"
      "ru"
      "*It started to rain at six. It's nine, and it **has been raining** for three hours.* Действие началось раньше и идёт сейчас. Частей три: *have* или *has*, *been* и *-ing*. *It **is raining*** говорит только о том, что сейчас, и с *for three hours* этого мало."
      ["I've been waiting for an hour.", "It's been raining since morning."]
      { l1_contrast = "«Я жду уже час»: по-русски настоящее, поэтому рука тянется к *I'm waiting for an hour*. Но час начался в прошлом: *I've been waiting for an hour*." },
    expl
      "en.gram.perfect.continuous"
      "perfect-continuous"
      "short"
      "uz"
      "*It started to rain at six. It's nine, and it **has been raining** for three hours.* Harakat oldin boshlangan va hozir ham davom etyapti. Uchta qism kerak: *have* yoki *has*, *been* va *-ing*. *It **is raining*** faqat hozir haqida, *for three hours* bilan bu yetmaydi."
      ["I've been waiting for an hour.", "It's been raining since morning."]
      { l1_contrast = "*Bir soatdan beri kutyapman*: oʻzbekchada *kutyapman* hozirgi zamon. Inglizchada *-dan beri* boʻlsa, *have been waiting* kerak, *am waiting* emas." },
    expl
      "en.gram.perfect.continuous"
      "perfect-continuous"
      "why"
      "en"
      "The three parts do three jobs. *Have* ties the past to now, *been* is the third form of *be*, and *-ing* shows an action in progress. So the form looks at the action itself, not at its result: *I've **been painting** the kitchen*, that's why my hands are blue. *I've **painted** the kitchen*: it's done, come and see. How long goes with the first, how many with the second: *I've been writing letters all morning. I've written six letters.* *Know, own, like, believe* aren't actions, so they stay in the simple form: *I've **known** her for years.*"
      []
      {},
    expl
      "en.gram.perfect.continuous"
      "perfect-continuous"
      "why"
      "ru"
      "У трёх частей три работы. *Have* связывает прошлое с сегодня, *been* — третья форма от *be*, *-ing* показывает действие в процессе. Поэтому форма смотрит на само действие, а не на итог: *I've **been painting** the kitchen*, вот почему у меня синие руки. *I've **painted** the kitchen*: готово, идите смотреть. «Сколько времени» идёт с первой, «сколько штук» — со второй: *I've been writing letters all morning. I've written six letters.* *Know, own, like, believe* — не действия, и они остаются в простой форме: *I've **known** her for years.*"
      []
      {},
    expl
      "en.gram.perfect.continuous"
      "perfect-continuous"
      "why"
      "uz"
      "Uch qismning uchta ishi bor. *Have* oʻtmishni bugun bilan bogʻlaydi, *been* — *be* ning uchinchi shakli, *-ing* esa davom etayotgan harakatni koʻrsatadi. Shuning uchun bu shakl natijaga emas, harakatning oʻziga qaraydi: *I've **been painting** the kitchen*, qoʻllarim shuning uchun koʻk. *I've **painted** the kitchen*: tayyor, kelib koʻring. «Qancha vaqt» birinchisi bilan, «nechta» ikkinchisi bilan keladi: *I've been writing letters all morning. I've written six letters.* *Know, own, like, believe* harakat emas, ular oddiy shaklda qoladi: *I've **known** her for years.*"
      []
      {},
    # past perfect: раньше другого прошлого
    expl
      "en.gram.perfect.past-perfect"
      "past-perfect"
      "short"
      "en"
      "*We got to the station at ten. The train **had left** at nine.* The story is at ten o'clock. What happened before that takes *had* and the third form. *Had* is the same for everybody: *I had, she had, they had*. *I didn't recognise him. He **had changed** a lot.*"
      ["When we arrived, the shop had already closed.", "I was sure that I had seen her before."]
      {},
    expl
      "en.gram.perfect.past-perfect"
      "past-perfect"
      "short"
      "ru"
      "*We got to the station at ten. The train **had left** at nine.* История идёт в десять часов. То, что случилось до этого, берёт *had* и третью форму. *Had* одинаково для всех: *I had, she had, they had*. *I didn't recognise him. He **had changed** a lot.*"
      ["When we arrived, the shop had already closed.", "I was sure that I had seen her before."]
      { l1_contrast = "В русском отдельной формы нет, порядок показывает «уже» или «до этого»: «когда мы пришли, поезд уже ушёл». В английском это делает сам глагол: *had left*." },
    expl
      "en.gram.perfect.past-perfect"
      "past-perfect"
      "short"
      "uz"
      "*We got to the station at ten. The train **had left** at nine.* Hikoya soat oʻnda. Undan oldin boʻlgan narsa *had* va uchinchi shakl oladi. *Had* hamma uchun bir xil: *I had, she had, they had*. *I didn't recognise him. He **had changed** a lot.*"
      ["When we arrived, the shop had already closed.", "I was sure that I had seen her before."]
      { l1_contrast = "Oʻzbekchada *-gan edi* bor: *Biz kelganimizda poyezd ketgan edi*. *Had left* aynan shu: *ketgan edi*." },
    expl
      "en.gram.perfect.past-perfect"
      "past-perfect"
      "why"
      "en"
      "It is the present perfect moved into the past. *I'm not hungry, I **have** eaten* becomes *I wasn't hungry, I **had** eaten*. The form matters when order changes the meaning. *When I came, they **left***: I came, and then they went. *When I came, they **had left***: the room was empty. When the order is clear from *before* or *after*, the past simple is often enough: *We washed up after the guests left.* So don't put *had* into every sentence about the past, only into a step back."
      []
      {},
    expl
      "en.gram.perfect.past-perfect"
      "past-perfect"
      "why"
      "ru"
      "Это *present perfect*, сдвинутый в прошлое. *I'm not hungry, I **have** eaten* превращается в *I wasn't hungry, I **had** eaten*. Форма важна там, где порядок меняет смысл. *When I came, they **left***: я пришёл, и тогда они ушли. *When I came, they **had left***: комната была пуста. Если порядок понятен из *before* или *after*, часто хватает *past simple*: *We washed up after the guests left.* Так что *had* нужен не в каждой фразе о прошлом, а только при шаге назад."
      []
      {},
    expl
      "en.gram.perfect.past-perfect"
      "past-perfect"
      "why"
      "uz"
      "Bu oʻtmishga surilgan *present perfect*. *I'm not hungry, I **have** eaten* endi *I wasn't hungry, I **had** eaten* boʻladi. Tartib maʼnoni oʻzgartiradigan joyda bu shakl muhim. *When I came, they **left***: men keldim, shunda ular ketishdi. *When I came, they **had left***: xona boʻsh edi. Tartib *before* yoki *after* dan tushunarli boʻlsa, koʻpincha *past simple* yetadi: *We washed up after the guests left.* Demak, *had* oʻtmish haqidagi har gapga emas, faqat bir qadam orqaga qaytganda kerak."
      []
      {},
  ],
} | s.File
