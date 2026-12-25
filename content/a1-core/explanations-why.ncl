# CEFR A1 core: why each rule works the way it does (docs/02, «Объяснение»).
# The short explanation says what to do; this one gives the reason, one contrast
# pair and what the learner's own language does there. Each language is written,
# not translated.
let s = import "../lib/schema.ncl" in
let why = fun kc_id prefix texts =>
  std.array.map
    (fun lang_code =>
      {
        id = "%{prefix}.why.%{lang_code}",
        target = { kind = "kc", id = kc_id },
        depth = "why",
        lang = lang_code,
        body = texts."%{lang_code}",
        review = { status = "draft" },
      }
    )
    ["en", "ru", "uz"]
in
{
  explanations =
    std.array.flatten [
      why
        "en.gram.adjective.position"
        "expl.a1.adjective-position"
        {
          en = "An English adjective has no ending that ties it to its noun, so its place does the job. In front of the noun it says which one we mean: *Give me the **red** cup.* After *be* it adds something new: *The cup is **red**.* It takes no *-s*, because the noun already shows the number: *three **red** cups*. With two adjectives, what we think comes before what is a fact: *a **beautiful old** house*.",
          ru = "В русском прилагательное привязано к слову окончанием: «красная чашка», «красные чашки». В английском окончания нет, и связь держится на месте. Перед существительным прилагательное говорит, какая именно вещь: *Give me the **red** cup.* После *be* оно сообщает новое: *The cup is **red**.* *-S* ему не нужно: число уже видно у существительного, *three **red** cups*. Если прилагательных два, сначала идёт мнение, потом факт: *a **beautiful old** house*.",
          uz = "Oʻzbekchada ham sifat oʻzgarmaydi: *qizil stakan, qizil stakanlar*. Inglizchada xuddi shunday: *a **red** cup, three **red** cups*, sonni ot koʻrsatadi. Farqi joyida. Otdan oldin sifat qaysi narsa ekanini aytadi: *Give me the **red** cup.* *Be* dan keyin yangi gap aytadi: *The cup is **red**.* Ikki sifat boʻlsa, avval fikr, keyin fakt keladi: *a **beautiful old** house*.",
        },
      why
        "en.gram.adverb.frequency"
        "expl.a1.adverb-frequency"
        {
          en = "*Am, is, are* and *can* let the adverb stand after them: *She is **always** late. I can **never** find my keys.* An ordinary verb keeps it in front: *She **always** comes late.* When *do* appears, it goes first and the adverb still stands right before the verb: *I don't **usually** have breakfast.* So one question is enough: where is the ordinary verb? The adverb is just before it. If there isn't one, the adverb is after *be*. *Usually* and *sometimes* can also open the sentence: ***Sometimes** I walk home.*",
          ru = "*Am, is, are* и *can* пропускают наречие после себя: *She is **always** late. I can **never** find my keys.* Обычный глагол держит его перед собой: *She **always** comes late.* Когда появляется *do*, оно встаёт раньше, а наречие по-прежнему прямо перед глаголом: *I don't **usually** have breakfast.* Поэтому хватает одного вопроса: где обычный глагол? Наречие сразу перед ним. Обычного глагола нет — наречие после *be*. *Usually* и *sometimes* могут и открывать фразу: ***Sometimes** I walk home.*",
          uz = "*Am, is, are* va *can* ravishni oʻzidan keyin qoʻyadi: *She is **always** late. I can **never** find my keys.* Oddiy feʼl uni oldida ushlaydi: *She **always** comes late.* *Do* paydo boʻlsa, u oldinroq turadi, ravish esa baribir feʼlning oldida: *I don't **usually** have breakfast.* Demak, bitta savol yetadi: oddiy feʼl qayerda? Ravish uning oldida. Oddiy feʼl yoʻq boʻlsa, *be* dan keyin. *Usually* va *sometimes* gap boshida ham kela oladi: ***Sometimes** I walk home.*",
        },
      why
        "en.gram.be.present-affirmative"
        "expl.a1.be-affirmative"
        {
          en = "An English sentence needs a verb, and the verb shows the time. In *She is at home* the word *is* adds almost no meaning, but it says *now*. Change it and the time changes: *She **was** at home.* That is all *be* does here, so it isn't added to other verbs. *Live* is already a verb: *I **live** here*, not *I am live here*. A quick check: is there another verb in the sentence? If not, you need *am, is* or *are*.",
          ru = "В русском этот глагол виден в прошлом: «Она **была** дома». В настоящем он пропадает: «Она дома». В английском он не пропадает никогда, потому что время показывает глагол: *She **is** at home* — сейчас, *She **was** at home* — раньше. Больше *be* здесь ничего не делает, поэтому к другим глаголам его не добавляют. *Live* — уже глагол: *I **live** here*, а не *I am live here*. Проверка: есть во фразе другой глагол? Если нет, нужно *am, is* или *are*.",
          uz = "Oʻzbekchada bu ishni qoʻshimcha bajaradi: *Men shifokor**man**, sen shifokor**san***. Inglizchada u alohida soʻz: *I **am** a doctor, you **are** a doctor*. Uchinchi shaxsda oʻzbekcha gap qoʻshimchasiz ham toʻliq: *U uyda*. Inglizchada *is* qolishi shart: *She **is** at home*, chunki zamonni feʼl koʻrsatadi: *She **was** at home* — oldin. *Be* boshqa feʼlga qoʻshilmaydi: *I **live** here*, *I am live here* emas. Tekshirish oson: gapda boshqa feʼl bormi? Yoʻq boʻlsa, *am, is* yoki *are* kerak.",
        },
      why
        "en.gram.be.present-negative"
        "expl.a1.be-negative"
        {
          en = "*Be* can take *not* by itself. Other verbs can't, they need *do*: *I'm **not** tired*, but *I **don't** work here*. So look at the verb first. If it is *am, is, are*, just add *not*. There are two short forms, and they mean the same: *He **isn't** here* and *He**'s not** here*. In the first *not* joins the verb, in the second the verb joins the person. *Am* doesn't join with *not*, so *I* has only one short form: *I'm not*.",
          ru = "*Be* присоединяет *not* само. Другие глаголы так не умеют, им нужно *do*: *I'm **not** tired*, но *I **don't** work here*. Поэтому сначала посмотрите на глагол: если это *am, is, are*, просто добавьте *not*. Кратких форм две, и значат они одно и то же: *He **isn't** here* и *He**'s not** here*. В первой *not* слилось с глаголом, во второй глагол слился с *he*. *Am* с *not* не сливается, поэтому у *I* краткая форма одна: *I'm not*.",
          uz = "*Be* ga *not* toʻgʻridan-toʻgʻri qoʻshiladi. Boshqa feʼllar bunday qila olmaydi, ularga *do* kerak: *I'm **not** tired*, lekin *I **don't** work here*. Oʻzbekchada ham ikki xil: *charchagan **emas**man* va *ishla**may**man*. Shuning uchun avval feʼlga qarang: *am, is, are* boʻlsa, *not* qoʻshing. Qisqa shakl ikkita, maʼnosi bir: *He **isn't** here* va *He**'s not** here*. *Am* bilan *not* birikmaydi, shuning uchun *I* da bitta qisqa shakl bor: *I'm not*.",
        },
      why
        "en.gram.be.present-questions"
        "expl.a1.be-questions"
        {
          en = "In a statement the person comes first and the verb second. In a question they change places, and the listener hears at once that you want an answer. *Be* can make this move by itself: *You **are** a student → **Are** you a student?* Ordinary verbs stay where they are and send *do*: *You study here → **Do** you study here?* One question needs only one of them. *Are you study?* and *Do you are a student?* mix the two.",
          ru = "В утверждении сначала человек, потом глагол. В вопросе они меняются местами, и слушатель с первого слова понимает, что от него ждут ответа. В русском это делает голос, в английском — порядок слов. *Be* переходит вперёд само: *You **are** a student → **Are** you a student?* Обычные глаголы остаются на месте и посылают вперёд *do*: *You study here → **Do** you study here?* На один вопрос нужен один такой глагол. *Are you study?* и *Do you are a student?* смешивают оба способа.",
          uz = "Oʻzbekchada savolni *-mi* yasaydi va u oxirida turadi: *Sen talaba**misan**?* Inglizchada savol birinchi soʻzdan bilinadi: shaxs va feʼl oʻrin almashadi. *Be* oldinga oʻzi oʻtadi: *You **are** a student → **Are** you a student?* Oddiy feʼl joyida qoladi va oldinga *do* ni yuboradi: *You study here → **Do** you study here?* Bitta savolga ulardan bittasi yetadi. *Are you study?* va *Do you are a student?* ikkala usulni aralashtiradi.",
        },
      why
        "en.gram.can.ability"
        "expl.a1.can-ability"
        {
          en = "*Can* is a helper: it says that something is possible, and the next verb says what. Helpers of this kind have one form, so there is nowhere to put an *-s*, and no *to* follows. *Can* also does the work of *do*: ***Can** you swim? I **can't** swim.* Compare: *She **swims*** means that she does it, for example every Friday. *She **can swim*** means that she knows how, even if she hasn't been near water for a year.",
          ru = "*Can* — помощник: он говорит, что это возможно, а что именно, говорит следующий глагол. У таких помощников одна форма, поэтому *-s* поставить некуда, и *to* после них нет. Работу *do* он тоже берёт на себя: ***Can** you swim? I **can't** swim.* Сравните: *She **swims*** — она этим занимается, например по пятницам. *She **can swim*** — она умеет, даже если год не была у воды.",
          uz = "*Can* — yordamchi: u bu ishni qilsa boʻlishini aytadi, qaysi ish ekanini keyingi feʼl aytadi. Oʻzbekchada bu *-a olmoq*: *suza olaman*. Bunday yordamchining shakli bitta: *-s* olmaydi, keyin *to* kelmaydi. *Do* ning ishini ham oʻzi bajaradi: ***Can** you swim? I **can't** swim.* Solishtiring: *She **swims*** — u suzadi, masalan, har juma. *She **can swim*** — u suzishni biladi, bir yildan beri suvga tushmagan boʻlsa ham.",
        },
      why
        "en.gram.can.requests"
        "expl.a1.can-requests"
        {
          en = "*Can you open the window?* looks like a question about what you are able to do, but nobody doubts that you can. It is a request, so the answer is *Sure* or *Of course*, and then you open it. The person after *can* decides who gets up. *Can **I** open the window?*: I will do it, if you don't mind. *Can **you** open the window?*: you do it, please. *Could* asks for the same thing a little more politely: *Could you help me?*",
          ru = "*Can you open the window?* похоже на вопрос о том, умеете ли вы. Но в этом никто не сомневается: это просьба, как «не могли бы вы». Отвечают на неё *Sure* или *Of course* и открывают окно. Кто встанет, решает слово после *can*. *Can **I** open the window?* — открою я, если вы не против. *Can **you** open the window?* — откройте вы, пожалуйста. *Could* просит о том же чуть вежливее: *Could you help me?*",
          uz = "*Can you open the window?* qoʻlingizdan keladimi, degan savolga oʻxshaydi. Aslida bu iltimos, xuddi *ochib yubora olasizmi?* kabi. Unga *Sure* yoki *Of course* deb javob beriladi va deraza ochiladi. Kim turishini *can* dan keyingi soʻz hal qiladi. *Can **I** open the window?* — men ochaman, qarshi boʻlmasangiz. *Can **you** open the window?* — siz oching, iltimos. *Could* xuddi shuni sal muloyimroq soʻraydi: *Could you help me?*",
        },
      why
        "en.gram.present-continuous.affirmative"
        "expl.a1.continuous-affirmative"
        {
          en = "The two parts share the work. *Cooking* names the action and shows that it is going on. *Is* says who and when. That is why only *is* changes with the time: *She **is** cooking* is now, *She **was** cooking* is an hour ago. Neither part can do it alone: *She cooking* has no time in it. Compare: *She **cooks** well* is true even while she sleeps. *She **is cooking*** means there is something on the stove at this minute.",
          ru = "Две части делят работу. *Cooking* называет действие и показывает, что оно в процессе. *Is* говорит, кто и когда. Поэтому вместе со временем меняется только *is*: *She **is** cooking* — сейчас, *She **was** cooking* — час назад. По отдельности они не справляются: в *She cooking* нет времени. Сравните: *She **cooks** well* верно, даже когда она спит. *She **is cooking*** — прямо сейчас что-то стоит на плите. В русском и то и другое — «готовит».",
          uz = "Ikki qism ishni boʻlib oladi. *Cooking* harakatni aytadi va u davom etayotganini koʻrsatadi. *Is* kim va qachonligini aytadi. Shuning uchun zamon bilan faqat *is* oʻzgaradi: *She **is** cooking* — hozir, *She **was** cooking* — bir soat oldin. Oʻzbekchada farq xuddi shunday: *pishiradi* va *pishir**yap**ti*. *She **cooks** well* u uxlab yotganda ham toʻgʻri. *She **is cooking*** — ayni daqiqada gaz ustida biror narsa turibdi.",
        },
      why
        "en.gram.present-continuous.questions"
        "expl.a1.continuous-questions"
        {
          en = "English questions are built by one move: the first helper goes in front of the person. *She **is** working* already has a helper, so it moves: ***Is** she working?* *She works* has none, so *does* comes: ***Does** she work?* That is why *do* and *-ing* don't meet in one question: *Do you working?* has two different beginnings. A question word stands before the helper: *What **are** you doing?* The answer gives the helper back: *Yes, she **is**.*",
          ru = "Английский вопрос строится одним ходом: первый вспомогательный глагол встаёт перед человеком. В *She **is** working* он уже есть, он и переходит: ***Is** she working?* В *She works* его нет, поэтому приходит *does*: ***Does** she work?* Вот почему *do* и *-ing* в одном вопросе не встречаются: в *Do you working?* смешаны два начала. Вопросительное слово стоит перед помощником: *What **are** you doing?* В ответе помощник возвращается: *Yes, she **is**.*",
          uz = "Inglizcha savol bitta harakat bilan yasaladi: birinchi yordamchi feʼl shaxsning oldiga oʻtadi. *She **is** working* da u bor, oʻsha oʻtadi: ***Is** she working?* *She works* da u yoʻq, shuning uchun *does* keladi: ***Does** she work?* Shu sababli *do* va *-ing* bitta savolda uchrashmaydi: *Do you working?* da ikki xil boshlanish aralashgan. Soʻroq soʻzi yordamchidan oldin turadi: *What **are** you doing?* Javobda yordamchi qaytadi: *Yes, she **is**.*",
        },
      why
        "en.gram.determiner.demonstratives"
        "expl.a1.demonstratives"
        {
          en = "*This* and *that* don't measure metres. They show where the speaker stands: on my side is *this*, over there is *that*. I hold a shirt and say *I like **this** one*; you point at the one in the window: *And **that** one?* Time works in the same way. *This week* is the one we are in, *that week* is already behind us. The number comes from the noun: *this shoe, **these** shoes; that shoe, **those** shoes*.",
          ru = "*This* и *that* не измеряют метры. Они показывают, где стоит говорящий: на моей стороне — *this*, там — *that*. Я держу рубашку и говорю: *I like **this** one*, а вы показываете на ту, что в витрине: *And **that** one?* Со временем так же: *this week* — неделя, которая идёт, *that week* — та, что уже прошла. Число берётся от существительного: *this shoe, **these** shoes; that shoe, **those** shoes*. Рода, как в «этот» и «эта», нет.",
          uz = "*This* va *that* metrni oʻlchamaydi. Ular gapiruvchi qayerda turganini koʻrsatadi: men tomonda — *this* (*bu*), u yoqda — *that* (*ana u*). Koʻylakni ushlab turib *I like **this** one* deyman, siz vitrinadagisini koʻrsatasiz: *And **that** one?* Vaqt ham shunday: *this week* — hozirgi hafta, *that week* — oʻtib ketgani. Oʻzbekchada *bu* koʻplikda ham oʻzgarmaydi: *bu poyabzallar*. Inglizchada oʻzgaradi: *this shoe, **these** shoes; that shoe, **those** shoes*.",
        },
      why
        "en.gram.have.possession"
        "expl.a1.have-has"
        {
          en = "*Have* puts the owner first: ***I** have a car.* The owner is the subject, so the verb looks at the owner: *I have, she has*. *Has* is the same *-s* you know from *works*, only the word got shorter on the way. In other things *have* is an ordinary verb and needs *do*: ***Do** you **have** a car? I **don't have** a car.* Compare: *There is a car in the yard* says where the car is. *I have a car* says whose it is.",
          ru = "По-русски «у меня есть машина»: подлежащее здесь машина. В английском первым идёт владелец: ***I** have a car.* Он и есть подлежащее, поэтому глагол смотрит на него: *I have, she has*. *Has* — это то же *-s*, что в *works*, только слово укоротилось. В остальном *have* — обычный глагол, и ему нужно *do*: ***Do** you **have** a car? I **don't have** a car.* Сравните: *There is a car in the yard* — где машина. *I have a car* — чья она.",
          uz = "Oʻzbekchada *mening mashinam bor* deymiz: gapning egasi — mashina. Inglizchada birinchi boʻlib ega boʻlgan odam keladi: ***I** have a car.* Feʼl ham unga qaraydi: *I have, she has*. *Has* — *works* dagi oʻsha *-s*, faqat soʻz qisqargan. Qolganida *have* oddiy feʼl, unga *do* kerak: ***Do** you **have** a car? I **don't have** a car.* Solishtiring: *There is a car in the yard* — mashina qayerda. *I have a car* — u kimniki.",
        },
      why
        "en.gram.imperative"
        "expl.a1.imperative"
        {
          en = "There is no *you* because there is nobody else to mean: you are talking to the person in front of you. The verb is in its dictionary form, and *be* shows it best: ***Be** quiet!*, not *Are quiet!* *Don't* goes before any verb, *be* too: ***Don't be** late.* On signs, in recipes and instructions this form is neutral: *Add some salt.* Said to a person, it can sound like an order. *Please* helps, and *Can you…?* helps more.",
          ru = "*You* не говорят, потому что иметь в виду больше некого: вы обращаетесь к тому, кто перед вами. Глагол стоит в словарной форме, лучше всего это видно по *be*: ***Be** quiet!*, а не *Are quiet!* Окончаний, как в «открой» и «откройте», нет: *Open* годится и другу, и директору. *Don't* встаёт перед любым глаголом, и перед *be* тоже: ***Don't be** late.* В рецептах и на табличках такая форма нейтральна: *Add some salt.* В разговоре она похожа на приказ; *please* смягчает, а *Can you…?* смягчает сильнее.",
          uz = "*You* aytilmaydi, chunki boshqa odam nazarda tutilmaydi: siz oldingizdagi kishiga gapiryapsiz. Feʼl lugʻatdagi shaklida turadi, buni *be* yaxshi koʻrsatadi: ***Be** quiet!*, *Are quiet!* emas. *Och* va *oching* farqi yoʻq: *Open* doʻstga ham, direktorga ham bir xil. *Don't* har qanday feʼldan oldin keladi, *be* dan ham: ***Don't be** late.* Retsept va yozuvlarda bu shakl oddiy eshitiladi: *Add some salt.* Suhbatda buyruqqa oʻxshaydi: *please* yumshatadi, *Can you…?* undan ham koʻproq.",
        },
      why
        "en.gram.imperative.lets"
        "expl.a1.lets"
        {
          en = "The apostrophe hides a word: *let's* is *let **us***. *Us* is you and me, so I am in the group too. *Open the window* means that you do it. ***Let's** open the window* means that we decide together. And because *us* is already inside, no *we* follows: *Let's go*, not *Let's we go*. Without the apostrophe it is another word: *She **lets** me drive her car* means that she allows it.",
          ru = "За апострофом спрятано слово: *let's* — это *let **us***. *Us* — это вы и я, значит, я тоже участвую. *Open the window* — открываете вы. ***Let's** open the window* — решаем вместе. *Us* уже внутри, поэтому *we* дальше не ставят: *Let's go*, а не *Let's we go*. Русское «давай» так же обходится без «мы»: «давай пойдём». Без апострофа это другое слово: *She **lets** me drive her car* — она разрешает.",
          uz = "Apostrof ortida soʻz yashiringan: *let's* — bu *let **us***. *Us* — siz va men, demak, men ham qatnashaman. *Open the window* — siz ochasiz. ***Let's** open the window* — birga ochaylik. Oʻzbekchada buni *-aylik* bildiradi: *boraylik*. *Us* ichida bor, shuning uchun keyin *we* kelmaydi: *Let's go*, *Let's we go* emas. Apostrofsiz bu boshqa soʻz: *She **lets** me drive her car* — u ruxsat beradi.",
        },
      why
        "en.gram.quantifier.much-many"
        "expl.a1.much-many"
        {
          en = "Try to say *one, two, three* before the word. *Three friends* works, so *many friends*. *Three waters* doesn't, so *much water*. *Money* surprises people: you count dollars, but the word *money* itself is not counted. *How **much money**?*, but *how **many dollars**?* In ordinary statements English prefers *a lot of*, and it goes with both: *I have **a lot of** friends and **a lot of** work.* *Much* lives mostly in questions and negatives: *I don't have **much** time.*",
          ru = "Попробуйте поставить перед словом *one, two, three*. *Three friends* звучит, значит, *many friends*. *Three waters* — нет, значит, *much water*. В русском на всё одно «много», а здесь надо сначала решить, считается ли вещь. Удивляет слово *money*: считают доллары, а само *money* — нет. *How **much money**?*, но *how **many dollars**?* В обычных утверждениях чаще говорят *a lot of*, и оно подходит к обоим: *I have **a lot of** friends and **a lot of** work.* *Much* живёт в основном в вопросах и отрицаниях: *I don't have **much** time.*",
          uz = "Soʻz oldiga *one, two, three* qoʻyib koʻring. *Three friends* boʻladi, demak, *many friends*. *Three waters* boʻlmaydi, demak, *much water*. Oʻzbekchada hammasiga *koʻp* yetadi, bu yerda esa avval narsa sanaladimi, shuni hal qilamiz. *Money* hayron qoldiradi: dollarni sanaymiz, *money* soʻzining oʻzini emas. *How **much money**?*, lekin *how **many dollars**?* Oddiy darak gapda koʻproq *a lot of* deyiladi, u ikkalasiga ham toʻgʻri keladi: *I have **a lot of** friends and **a lot of** work.* *Much* asosan savol va inkorda yashaydi: *I don't have **much** time.*",
        },
      why
        "en.gram.noun.plural-irregular"
        "expl.a1.plural-irregular"
        {
          en = "Long ago English had several ways to make a plural. Later almost every word moved to *-s*. The words people said every day were too familiar to change, and they kept the old form. There are two patterns. The vowel changes: *man – men, foot – feet, tooth – teeth, mouse – mice*. Or an old ending stays: *child – child**ren***. They are plural already, so they need no *-s* and they take *are*: *The children **are** at school. Those people **are** from Samarkand.*",
          ru = "Когда-то в английском было несколько способов образовать множественное число. Потом почти все слова перешли на *-s*. А те, что звучали каждый день, были слишком привычны и сохранили старую форму. Так и в русском: «ребёнок – дети», «человек – люди». Образцов два. Меняется гласная: *man – men, foot – feet, tooth – teeth, mouse – mice*. Или остаётся старое окончание: *child – child**ren***. Это уже множественное число, поэтому *-s* не нужно, а глагол — *are*: *The children **are** at school. Those people **are** from Samarkand.*",
          uz = "Qadimda ingliz tilida koʻplik bir necha usulda yasalgan. Keyin deyarli hamma soʻz *-s* ga oʻtgan. Har kuni aytiladigan soʻzlar esa eski shaklini saqlab qolgan. Ikkita namuna bor. Unli oʻzgaradi: *man – men, foot – feet, tooth – teeth, mouse – mice*. Yoki eski qoʻshimcha qoladi: *child – child**ren***. Bular allaqachon koʻplik, shuning uchun *-s* kerak emas, feʼl esa *are*: *The children **are** at school. Those people **are** from Samarkand.*",
        },
      why
        "en.gram.noun.plural-regular"
        "expl.a1.plural-regular"
        {
          en = "The spelling follows the ear. *Books* is easy to say. But *box* already ends in a hiss, and one more *s* would be lost in it. So a vowel comes in between, and the word gets one more beat: *box* is one, *box**es*** is two. *Bus, watch* and *dish* do the same. *Y* changes only after a consonant: *city – cities*, but *day – days*. A number doesn't replace the ending: *ten book**s***.",
          ru = "Написание идёт за слухом. *Books* сказать легко. А *box* уже кончается на свистящий звук, и ещё одно *s* в нём потеряется. Поэтому между ними встаёт гласная, и слово становится на слог длиннее: *box* — один слог, *box**es*** — два. Так же ведут себя *bus, watch* и *dish*. *Y* меняется только после согласной: *city – cities*, но *day – days*. После любого числа больше одного форма одна и та же: *two book**s**, ten book**s***, без разницы, как в «две книги» и «десять книг».",
          uz = "Yozuv talaffuzga ergashadi. *Books* ni aytish oson. *Box* esa allaqachon *s* tovushi bilan tugaydi, yana bitta *s* eshitilmay qoladi. Shuning uchun oraga unli kiradi va soʻz bir boʻgʻinga uzayadi: *box* — bitta, *box**es*** — ikkita. *Bus, watch* va *dish* ham shunday. *Y* faqat undoshdan keyin oʻzgaradi: *city – cities*, lekin *day – days*. Oʻzbekchada sondan keyin *-lar* kerak emas: *oʻnta kitob*. Inglizchada *-s* qoladi: *ten book**s***.",
        },
      why
        "en.gram.possessive.adjectives"
        "expl.a1.possessive-adjectives"
        {
          en = "These words look back at the owner, not forward at the thing. *Lola and **her** brother*: Lola is a woman, so *her*. *Timur and **his** sister*: Timur is a man, so *his*. The thing doesn't matter, one or many: ***his** key, **his** keys*. English likes to name the owner where other languages leave it out: *Wash **your** hands. She put on **her** coat.* And watch the apostrophe: ***its** name* is the name of the dog, ***it's*** is *it is*.",
          ru = "Эти слова смотрят назад, на владельца, а не вперёд, на вещь. *Lola and **her** brother*: Лола женщина, поэтому *her*. *Timur and **his** sister*: Тимур мужчина, поэтому *his*. Слова «свой» в английском нет, его место занимает то же слово: *I love **my** job, she loves **her** job*. И владельца называют там, где по-русски его опускают: «вымой руки» — *Wash **your** hands*. Следите за апострофом: ***its** name* — имя собаки, а ***it's*** — это *it is*.",
          uz = "Oʻzbekchada *uning* erkakka ham, ayolga ham toʻgʻri keladi. Inglizchada egasiga qaraymiz: *Lola and **her** brother* — Lola ayol, shuning uchun *her*. *Timur and **his** sister* — Timur erkak, shuning uchun *his*. *Oʻz* uchun alohida soʻz yoʻq: *I love **my** job, she loves **her** job*. Oʻzbekchada egani qoʻshimcha koʻrsatadi: *qoʻling**ni** yuv*. Inglizchada alohida soʻz kerak: *Wash **your** hands.* Apostrofga qarang: ***its** name* — itning nomi, ***it's*** — bu *it is*.",
        },
      why
        "en.gram.possessive.s"
        "expl.a1.possessive-s"
        {
          en = "The owner comes first and the thing second, and *'s* joins them. You can make a chain: *my brother**'s** friend**'s** car*. Read it from the end: the car of the friend of my brother. If the owner already ends in the plural *-s*, only the apostrophe is added: *my parents**'** house*. You can't hear it, but you can see it. *My **friend's** car*: one friend. *My **friends'** car*: they share it. *Children* has no *-s*, so it takes the full ending: *children**'s** books*.",
          ru = "Сначала владелец, потом вещь, а *'s* их соединяет. В русском наоборот: «машина брата». Можно строить цепочку: *my brother**'s** friend**'s** car* — читайте с конца: машина друга моего брата. Если владельцев много и слово уже кончается на *-s*, добавляют один апостроф: *my parents**'** house*. На слух разницы нет, она видна на письме. *My **friend's** car* — один друг. *My **friends'** car* — машина у друзей общая. У *children* своего *-s* нет, поэтому окончание полное: *children**'s** books*.",
          uz = "Avval egasi, keyin narsa, *'s* ularni bogʻlaydi. Tartib oʻzbekchadagidek: *akam**ning** mashinasi* — *my brother**'s** car*. Zanjir ham tuzsa boʻladi: *my brother**'s** friend**'s** car* — akamning doʻstining mashinasi. Egalar koʻp boʻlib, soʻz *-s* bilan tugasa, faqat apostrof qoʻshiladi: *my parents**'** house*. Farq eshitilmaydi, lekin yozuvda koʻrinadi. *My **friend's** car* — bitta doʻst. *My **friends'** car* — mashina doʻstlarniki. *Children* da *-s* yoʻq, shuning uchun toʻliq qoʻshimcha: *children**'s** books*.",
        },
      why
        "en.gram.preposition.place"
        "expl.a1.preposition-place"
        {
          en = "The three words are three ways to see a place. *In* sees a space with sides: *in a box, in the kitchen, in Tashkent*. *On* sees a surface or a line: *on the wall, on the floor, on the road*. *At* sees a point on the map, and the size doesn't matter: *at the bus stop, at work*. The same building can be two of them. *She's **in** the school*: inside the walls. *She's **at** school*: she is there for her lessons.",
          ru = "Три слова — три способа увидеть место. *In* видит пространство со стенками: *in a box, in the kitchen, in Tashkent*. *On* видит поверхность или линию: *on the wall, on the floor, on the road*. *At* видит точку на карте, и размер не важен: *at the bus stop, at work*. Поэтому «на» не всегда *on*: «на работе» — *at work*, «на кухне» — *in the kitchen*. Одно здание можно увидеть двояко. *She's **in** the school* — внутри здания. *She's **at** school* — она на занятиях.",
          uz = "Oʻzbekchada bitta *-da* yetadi: *qutida, devorda, ishda*. Inglizchada joyni uch xil koʻramiz. *In* — devorlari bor boʻshliq: *in a box, in the kitchen, in Tashkent*. *On* — sirt yoki chiziq: *on the wall, on the floor, on the road*. *At* — xaritadagi nuqta, kattaligi muhim emas: *at the bus stop, at work*. Bitta binoni ikki xil koʻrish mumkin. *She's **in** the school* — bino ichida. *She's **at** school* — u darsda.",
        },
      why
        "en.gram.preposition.time"
        "expl.a1.preposition-time"
        {
          en = "Time works like place. *In* is a space that something happens inside: *in 2026, in winter, in July*. *On* is one page of the calendar: *on Friday, on the first of May*. *At* is a point on the clock: *at half past six*. A part of the day is a space, *in the morning*. But when you name the day, the day wins: ***on** Monday morning*. Before *this, next, last* and *every* there is no preposition at all: *See you **next Friday**.*",
          ru = "Время устроено как место. *In* — пространство, внутри которого что-то происходит: *in 2026, in winter, in July*. *On* — один листок календаря: *on Friday, on the first of May*. *At* — точка на часах: *at half past six*. Часть дня — это пространство: *in the morning*. Но если назван день, побеждает день: ***on** Monday morning*. Перед *this, next, last* и *every* предлога нет совсем, хотя в русском он есть: «в следующую пятницу» — *next Friday*.",
          uz = "Vaqt ham joyga oʻxshaydi. *In* — ichida biror narsa boʻladigan oraliq: *in 2026, in winter, in July*. *On* — kalendarning bitta varagʻi: *on Friday, on the first of May*. *At* — soatdagi nuqta: *at half past six*. Kunning qismi — oraliq: *in the morning*. Lekin kun nomi aytilsa, kun yutadi: ***on** Monday morning*. *This, next, last* va *every* oldida predlog umuman yoʻq: *See you **next Friday**.*",
        },
      why
        "en.gram.present-simple.affirmative"
        "expl.a1.present-affirmative"
        {
          en = "The name *present* is a little misleading. This tense is not about this minute, it is about how things usually are: habits, facts, timetables. *I **drink** tea* doesn't say that there is a cup in my hand. If there is, I say *I'm drinking tea*. The verb has no ending because *I, you, we* or *they* already says who it is. English lost almost all its endings long ago, and only one is left in this tense: the *-s* after *he, she, it*.",
          ru = "Название «настоящее» немного обманывает. Это время не про текущую минуту, а про то, как бывает обычно: привычки, факты, расписания. *I **drink** tea* не значит, что у меня в руке чашка. Если она в руке, говорят *I'm drinking tea*. Русское «пью» покрывает оба случая. Окончания нет, потому что *I, you, we* или *they* уже сказало, кто это. Почти все свои окончания английский давно потерял, в этом времени осталось одно: *-s* после *he, she, it*.",
          uz = "*Present* nomi biroz chalgʻitadi. Bu zamon shu daqiqa haqida emas, odatda qanday boʻlishi haqida: odat, fakt, jadval. Oʻzbekcha *ichaman* ga toʻgʻri keladi, *ichyapman* ga emas. *I **drink** tea* — qoʻlimda piyola bor degani emas. Qoʻlda boʻlsa, *I'm drinking tea* deymiz. Qoʻshimcha yoʻq, chunki kimligini *I, you, we* yoki *they* aytib boʻldi. Ingliz tili qoʻshimchalarining deyarli hammasini yoʻqotgan, bu zamonda bittasi qolgan: *he, she, it* dan keyingi *-s*.",
        },
      why
        "en.gram.present-simple.negative"
        "expl.a1.present-negative"
        {
          en = "An ordinary verb can't take *not* by itself, so *do* comes to help. The helper takes all the grammar, and the verb keeps only the meaning. That is why there is one *-s*, and it sits on the helper: *She live**s** here → She do**es**n't live here.* *Am, is, are* need no help: *She **isn't** at home.* Compare: *He **doesn't work*** means that he has no job. *He **isn't at work*** means that he is somewhere else now.",
          ru = "Обычный глагол не может взять *not* сам, поэтому на помощь приходит *do*. Помощник забирает всю грамматику, а глаголу остаётся только значение. Поэтому *-s* одно, и стоит оно у помощника: *She live**s** here → She do**es**n't live here.* *Am, is, are* помощь не нужна: *She **isn't** at home.* Сравните: *He **doesn't work*** — у него нет работы. *He **isn't at work*** — он сейчас не на работе.",
          uz = "Oʻzbekchada inkor feʼlning ichiga kiradi: *yasha**may**di*. Inglizcha oddiy feʼl *not* ni oʻzi ololmaydi, shuning uchun *do* yordamga keladi. Yordamchi butun grammatikani oladi, feʼlda faqat maʼno qoladi. Shu sababli *-s* bitta va u yordamchida turadi: *She live**s** here → She do**es**n't live here.* *Am, is, are* ga yordam kerak emas: *She **isn't** at home.* Solishtiring: *He **doesn't work*** — uning ishi yoʻq. *He **isn't at work*** — u hozir ishda emas.",
        },
      why
        "en.gram.present-simple.questions"
        "expl.a1.present-questions"
        {
          en = "A question needs a helper in front of the person. *You like tea* has no helper that we can see, so English takes *do*. It means nothing here, it only opens the question. With *he, she, it* the *-s* goes to the helper, and the verb loses it: *He play**s** → Do**es** he play?* Sometimes you meet two: ***Do** you **do** any sport?* The first *do* is the helper, the second is the real verb. *Where, what, when* stand before the helper: ***Where do** you live?*",
          ru = "Вопросу нужен помощник перед человеком. В *You like tea* его не видно, поэтому английский берёт *do*. Сам он ничего не значит, он только открывает вопрос. С *he, she, it* окончание *-s* уходит к помощнику, и глагол его теряет: *He play**s** → Do**es** he play?* Иногда их два: ***Do** you **do** any sport?* Первое *do* — помощник, второе — настоящий глагол «заниматься». *Where, what, when* стоят перед помощником: ***Where do** you live?*",
          uz = "Savolga shaxsdan oldin yordamchi kerak. *You like tea* da u koʻrinmaydi, shuning uchun ingliz tili *do* ni oladi. Uning oʻz maʼnosi yoʻq, u oʻzbekcha *-mi* kabi savolni bildiradi, faqat boshida turadi. *He, she, it* bilan *-s* yordamchiga oʻtadi, feʼl uni yoʻqotadi: *He play**s** → Do**es** he play?* Baʼzan ikkitasi uchraydi: ***Do** you **do** any sport?* Birinchi *do* — yordamchi, ikkinchisi — haqiqiy feʼl. *Where, what, when* yordamchidan oldin keladi: ***Where do** you live?*",
        },
      why
        "en.gram.present-simple.third-person-s"
        "expl.a1.present-third-person"
        {
          en = "Once every person had its own ending in English. All of them have gone except this one. The meaning is clear without it, and that is why it is so easy to forget. One picture helps: there is a single *-s* for the two words. *The dog**s** bark*: it is on the noun. *The dog bark**s***: it is on the verb. And remember who hides behind *he, she, it*: *my brother, the bus, this shop*. *The shop close**s** at nine.*",
          ru = "Когда-то в английском у каждого лица было своё окончание, как в русском: «живу, живёшь, живёт». Осталось от них одно *-s*. Смысл ясен и без него, поэтому его так легко забыть. Помогает картинка: на два слова одно *-s*. *The dog**s** bark* — оно у существительного. *The dog bark**s*** — оно у глагола. И помните, кто прячется за *he, she, it*: *my brother, the bus, this shop*. *The shop close**s** at nine.*",
          uz = "Qadimda ingliz tilida har bir shaxsning oʻz qoʻshimchasi boʻlgan, oʻzbekchadagi kabi: *yashay**man**, yashay**san**, yashay**di***. Ulardan faqat *-s* qolgan. Maʼno usiz ham tushunarli, shuning uchun uni unutish oson. Bitta rasm yordam beradi: ikki soʻzga bitta *-s*. *The dog**s** bark* — u otda. *The dog bark**s*** — u feʼlda. *He, she, it* ortida kim borligini eslang: *my brother, the bus, this shop*. *The shop close**s** at nine.*",
        },
      why
        "en.gram.pronoun.object"
        "expl.a1.pronoun-object"
        {
          en = "With names, only the order tells you who does what: *Timur called Lola*, *Lola called Timur*. Pronouns are older in this and also change their form: ***He** called **her**. **She** called **him**.* There are two places for the second form: after a verb, *I know **them***, and after a preposition, *Come with **us***. *You* and *it* stay the same everywhere. With two people, take one away to check: *He invited Timur and **me***, because *He invited **me***.",
          ru = "У имён, кто что делает, видно только по порядку: *Timur called Lola*, *Lola called Timur*. Местоимения сохранили старую привычку и меняют форму, как «он – его»: ***He** called **her**. **She** called **him**.* Но форма на всё одна: *him* — это и «его», и «ему», и «с ним». Мест для неё два: после глагола, *I know **them***, и после предлога, *Come with **us***. *You* и *it* не меняются. Если людей двое, уберите одного и проверьте: *He invited Timur and **me***, потому что *He invited **me***.",
          uz = "Ismlarda kim nima qilgani faqat tartibdan bilinadi: *Timur called Lola*, *Lola called Timur*. Olmosh esa shaklini ham oʻzgartiradi: ***He** called **her**. **She** called **him**.* Oʻzbekchada *uni, unga, u bilan* har xil, inglizchada shakl bitta: *him*. Uning ikkita joyi bor: feʼldan keyin, *I know **them***, va predlogdan keyin, *Come with **us***. *You* va *it* oʻzgarmaydi. Odam ikkita boʻlsa, birini olib tashlab tekshiring: *He invited Timur and **me***, chunki *He invited **me***.",
        },
      why
        "en.gram.pronoun.subject"
        "expl.a1.pronoun-subject"
        {
          en = "The place before the verb can't be empty. Even when nobody does anything, English puts a word there: ***It**'s raining. **It**'s five o'clock. **It**'s far.* This *it* means nothing, it only keeps the place. One word is enough, so a name and a pronoun don't stand together: *My brother **works** here*, not *My brother he works here*. *He* and *she* are for people, *it* is for things: *Where's my phone? — **It**'s on the table.*",
          ru = "Место перед глаголом не бывает пустым. Даже когда никто ничего не делает, английский что-то туда ставит: ***It**'s raining. **It**'s five o'clock. **It**'s far.* По-русски здесь ничего нет: «темно», «далеко». Это *it* ничего не значит, оно держит место. Одного слова достаточно, поэтому имя и местоимение рядом не стоят: *My brother **works** here*, а не *My brother he works here*. *He* и *she* — о людях, о вещах — *it*, даже если по-русски это «он»: *Where's my phone? — **It**'s on the table.*",
          uz = "Feʼldan oldingi joy boʻsh qolmaydi. Oʻzbekchada *Bordim* deyish yetarli, qoʻshimcha kimligini aytadi. Inglizchada *went* aytmaydi, shuning uchun *I went*. Hech kim hech narsa qilmasa ham, u yerga soʻz qoʻyiladi: ***It**'s raining. **It**'s five o'clock. **It**'s far.* Bu *it* ning maʼnosi yoʻq, u joyni ushlab turadi. Bitta soʻz yetadi: *My brother **works** here*, *My brother he works here* emas. *U* uchta soʻzga boʻlinadi: erkak — *he*, ayol — *she*, narsa — *it*.",
        },
      why
        "en.gram.question.words"
        "expl.a1.question-words"
        {
          en = "Think of a sentence with a hole: *You live in ___.* The question word takes the place of what you don't know and moves to the front: ***Where** do you live?* The rest is an ordinary question with its helper. If there was a preposition, it usually stays behind: *You are from ___ → Where are you **from**?* Two words are easy to mix. *What* is open: *What music do you like?* *Which* offers a choice: *Which bus, the 11 or the 51?*",
          ru = "Представьте фразу с дыркой: *You live in ___.* Вопросительное слово встаёт вместо того, чего вы не знаете, и переходит вперёд: ***Where** do you live?* Остальное — обычный вопрос со своим помощником. Если был предлог, он чаще всего остаётся в конце, хотя по-русски ушёл бы вперёд: *You are from ___ → Where are you **from**?* Два слова легко спутать. *What* спрашивает открыто: *What music do you like?* *Which* предлагает выбор: *Which bus, the 11 or the 51?*",
          uz = "Boʻsh joyi bor gapni tasavvur qiling: *You live in ___.* Soʻroq soʻzi siz bilmagan narsaning oʻrnini egallaydi. Oʻzbekchada u joyida qoladi: *Sen **qayerda** yashaysan?* Inglizchada oldinga chiqadi: ***Where** do you live?* Qolgani — yordamchisi bor oddiy savol. Predlog boʻlsa, odatda oxirida qoladi: *You are from ___ → Where are you **from**?* Ikki soʻzni adashtirish oson. *What* ochiq soʻraydi: *What music do you like?* *Which* tanlash uchun beradi: *Which bus, the 11 or the 51?*",
        },
      why
        "en.gram.question.short-answers"
        "expl.a1.short-answers"
        {
          en = "The helper of the question comes back in the answer: ***Do** you…? — I **do**. **Is** she…? — She **is**. **Can** they…? — They **can**.* It stands for the whole sentence: *Yes, I do* is *Yes, I like tea*. So the main verb has nothing more to say. The last word of the answer is said clearly, and that is why it isn't shortened: *Yes, I **am***, not *Yes, I'm*. In a negative *not* comes last, so the short form is fine: *No, I'm **not**.*",
          ru = "Помощник из вопроса возвращается в ответе: ***Do** you…? — I **do**. **Is** she…? — She **is**. **Can** they…? — They **can**.* Он заменяет всю фразу: *Yes, I do* — это *Yes, I like tea*. Поэтому главному глаголу добавить уже нечего. По-русски повторяют как раз глагол: «Любишь чай? — Люблю». Последнее слово ответа произносят отчётливо и потому не сокращают: *Yes, I **am***, а не *Yes, I'm*. В отрицании последним идёт *not*, и там можно короче: *No, I'm **not**.*",
          uz = "Savoldagi yordamchi javobda qaytadi: ***Do** you…? — I **do**. **Is** she…? — She **is**. **Can** they…? — They **can**.* U butun gapning oʻrnida turadi: *Yes, I do* — bu *Yes, I like tea*. Shuning uchun asosiy feʼl kerak emas. Oʻzbekchada aynan feʼl takrorlanadi: *Choyni yoqtirasanmi? — Yoqtiraman*. Javobning oxirgi soʻzi aniq aytiladi, shuning uchun qisqarmaydi: *Yes, I **am***, *Yes, I'm* emas. Inkorda oxirida *not* turadi, u yerda qisqarsa boʻladi: *No, I'm **not**.*",
        },
      why
        "en.gram.quantifier.some-any"
        "expl.a1.some-any"
        {
          en = "*Some* means there is a certain amount, and I have it in mind. *Any* leaves the amount open, and it may be nothing. So *some* fits a fact, *There's **some** milk in the fridge*, and *any* fits a negative or a question: *Is there **any** milk?* But a question can expect a *yes*. *Would you like **some** tea?* I am already holding the teapot. And *any* in a statement means *no matter which*: *Take **any** seat.*",
          ru = "*Some* значит, что какое-то количество есть и я его имею в виду. *Any* оставляет количество открытым, может быть, и ноль. Поэтому *some* подходит факту, *There's **some** milk in the fridge*, а *any* — отрицанию и вопросу: *Is there **any** milk?* Но иногда спрашивают, ожидая «да»: *Would you like **some** tea?* Чайник уже у меня в руках. А *any* в утверждении значит «любой»: *Take **any** seat.* По-русски ни того, ни другого часто не говорят: «есть молоко», «нет молока».",
          uz = "*Some* — qandaydir miqdor bor va men uni nazarda tutyapman. *Any* miqdorni ochiq qoldiradi, balki nol ham boʻlar. Shuning uchun *some* faktga toʻgʻri keladi, *There's **some** milk in the fridge*, *any* esa inkor va savolga: *Is there **any** milk?* Baʼzan *ha* javobini kutib soʻraymiz: *Would you like **some** tea?* Choynak allaqachon qoʻlimda. Darak gapdagi *any* — *istalgan* degani: *Take **any** seat.*",
        },
      why
        "en.gram.there-is-are"
        "expl.a1.there-is-are"
        {
          en = "English doesn't like to start with news. *There* opens the door, and the new thing comes in after it: ***There's a cat** in the garden.* When the thing is already known, it can go first: ***The cat** is in the garden.* The first sentence says what is there, the second says where it is. That is why *a, some* or a number usually follows *there is*, not *the*. *There* itself is not a place here, so both can meet: *There's a good café **there**.*",
          ru = "Английский не любит начинать с новости. *There* открывает дверь, а новое входит следом: ***There's a cat** in the garden.* Известное может идти первым: ***The cat** is in the garden.* По-русски это порядок слов: «В саду кошка» и «Кошка в саду». Первая фраза говорит, что там есть, вторая — где это. Поэтому после *there is* обычно идёт *a, some* или число, а не *the*. Само *there* здесь не «там», и они могут встретиться: *There's a good café **there**.*",
          uz = "Ingliz tili gapni yangilikdan boshlashni yoqtirmaydi. *There* eshikni ochadi, yangi narsa undan keyin kiradi: ***There's a cat** in the garden.* Tanish narsa birinchi kela oladi: ***The cat** is in the garden.* Oʻzbekchada: *Bogʻda mushuk bor* va *Mushuk bogʻda*. Birinchi gap u yerda nima borligini, ikkinchisi u qayerdaligini aytadi. Shuning uchun *there is* dan keyin odatda *a, some* yoki son keladi, *the* emas. Bu *there* — *u yerda* degani emas, ikkalasi uchrashishi ham mumkin: *There's a good café **there**.*",
        },
      why
        "en.gram.verb.preposition"
        "expl.a1.verb-preposition"
        {
          en = "The preposition shows how the action gets to its object. *Look!* has no object, you just open your eyes. *Look **at** the board* aims them. The same with *Listen!* and *Listen **to** me*, *Wait!* and *Wait **for** me*. So the little word comes together with the object and goes away with it. Each verb has its own, and it often differs from your language. Some have none in English: *answer the question, phone me, enter the room*.",
          ru = "Предлог показывает, как действие добирается до своего предмета. В *Look!* предмета нет, просто откройте глаза. *Look **at** the board* направляет взгляд. Так же *Listen!* и *Listen **to** me*, *Wait!* и *Wait **for** me*. Маленькое слово приходит вместе с предметом и вместе с ним уходит. По-русски «слушать музыку» и «ждать автобус» обходятся без предлога, а в английском он нужен: *listen **to** music, wait **for** the bus*. Бывает наоборот: «ответить на вопрос» — *answer the question*, «войти в комнату» — *enter the room*.",
          uz = "Predlog harakat narsaga qanday yetib borishini koʻrsatadi. *Look!* da narsa yoʻq, shunchaki qarang. *Look **at** the board* koʻzni yoʻnaltiradi. *Listen!* va *Listen **to** me*, *Wait!* va *Wait **for** me* ham shunday. Kichik soʻz narsa bilan birga keladi va u bilan birga ketadi. Oʻzbekchada bu ishni kelishik bajaradi: *doska**ga** qara, avtobus**ni** kut*. Baʼzi feʼllarga inglizchada predlog kerak emas: *savol**ga** javob ber* — *answer the question*, *xona**ga** kir* — *enter the room*.",
        },
      why
        "en.gram.question.whose"
        "expl.a1.whose"
        {
          en = "*Whose* asks about the word *my, your, his* or *her*, and it stands in the same place, before the thing: ***his** phone → **whose** phone?* The two words don't separate, so the thing goes to the front as well: ***Whose phone** is this?* If the thing is clear, leave it out: *Whose is this?* *Who's* sounds the same but is *who is*. Say it in full to check. *Who is that?* works: *Who's that?* *Who is phone is this?* doesn't: *Whose phone is this?*",
          ru = "*Whose* спрашивает о слове *my, your, his* или *her* и стоит на том же месте, перед вещью: ***his** phone → **whose** phone?* Эти два слова не расстаются, поэтому вещь тоже уходит вперёд: ***Whose phone** is this?* В русском их можно разделить: «Чей это телефон?» Если вещь ясна, её опускают: *Whose is this?* *Who's* звучит так же, но это *who is*. Проверьте, сказав полностью. *Who is that?* годится: *Who's that?* *Who is phone is this?* не годится: *Whose phone is this?*",
          uz = "*Whose* (*kimning*) *my, your, his* yoki *her* haqida soʻraydi va oʻsha joyda, narsadan oldin turadi: ***his** phone → **whose** phone?* Bu ikki soʻz ajralmaydi, shuning uchun narsa ham oldinga chiqadi: ***Whose phone** is this?* Narsa aniq boʻlsa, uni aytmasa ham boʻladi: *Whose is this?* — *Bu kimniki?* *Who's* xuddi shunday eshitiladi, lekin u *who is*. Toʻliq aytib tekshiring. *Who is that?* boʻladi: *Who's that?* *Who is phone is this?* boʻlmaydi: *Whose phone is this?*",
        },
    ],
} | s.File
