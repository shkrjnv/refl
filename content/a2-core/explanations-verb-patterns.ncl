# CEFR A2 core, batch 7: explanations (docs/02, «Объяснение»).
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
    # want to do, decide to do
    expl
      "en.gram.verb-pattern.to-infinitive"
      "verb-to"
      "short"
      "en"
      "*The buses had stopped, so we **decided to walk** home. We **hoped to be** there by midnight.* After *want, decide, hope, promise, learn, refuse* the second verb comes with *to*. Only the first verb shows the time: *decided to **walk***, not *to walked*. For «no» put *not* before *to*: *We decided **not to** wait.*"
      ["She decided to stay.", "I don't know what to say."]
      {},
    expl
      "en.gram.verb-pattern.to-infinitive"
      "verb-to"
      "short"
      "ru"
      "*The buses had stopped, so we **decided to walk** home. We **hoped to be** there by midnight.* После *want, decide, hope, promise, learn, refuse* второй глагол идёт с *to*. Время показывает только первый глагол: *decided to **walk***, а не *to walked*. Отрицание *not* ставим перед *to*: *We decided **not to** wait.*"
      ["She decided to stay.", "I don't know what to say."]
      { l1_contrast = "Русский инфинитив обходится одним словом: «решил уйти». В английском это два слова: *decided **to leave***. А «не знаю, что делать» — *what **to** do*." },
    expl
      "en.gram.verb-pattern.to-infinitive"
      "verb-to"
      "short"
      "uz"
      "*The buses had stopped, so we **decided to walk** home. We **hoped to be** there by midnight.* *Want, decide, hope, promise, learn, refuse* dan keyin ikkinchi feʼl *to* bilan keladi. Zamonni faqat birinchi feʼl koʻrsatadi: *to walked* emas, *decided to **walk***. Inkor uchun *not* ni *to* dan oldin qoʻyamiz: *We decided **not to** wait.*"
      ["She decided to stay.", "I don't know what to say."]
      { l1_contrast = "*Ketmoqchiman, ketishga qaror qildim*: oʻzbekchada ikkinchi feʼl qoʻshimcha oladi. Inglizchada qoʻshimcha oʻrnida *to* turadi: *decided **to** leave*." },
    expl
      "en.gram.verb-pattern.to-infinitive"
      "verb-to"
      "why"
      "en"
      "Once *to* pointed in a direction, as it still does in *go to the park*. The verbs in this group look forward too: when you *want, plan, promise* or *decide*, the second action is still ahead of you. So *to* fits them. The verbs that take *-ing*, such as *enjoy* or *finish*, look at something that is already going on. This isn't a law, but it helps to guess. The same *to* comes after question words: *I don't know **what to wear**. Can you show me **how to open** this box?*"
      []
      {},
    expl
      "en.gram.verb-pattern.to-infinitive"
      "verb-to"
      "why"
      "ru"
      "Когда-то *to* указывало направление, как и сейчас в *go to the park*. Глаголы этой группы тоже смотрят вперёд: когда вы хотите, планируете, обещаете или решаете, второе действие ещё впереди. Поэтому им и подходит *to*. Глаголы с *-ing*, например *enjoy* и *finish*, смотрят на то, что уже идёт. Это не закон, но угадывать помогает. То же *to* стоит после вопросительных слов: *I don't know **what to wear**. Can you show me **how to open** this box?*"
      []
      {},
    expl
      "en.gram.verb-pattern.to-infinitive"
      "verb-to"
      "why"
      "uz"
      "Bir paytlar *to* yoʻnalishni koʻrsatgan, hozir ham *go to the park* da shunday. Bu guruhdagi feʼllar ham oldinga qaraydi: xohlasangiz, rejalasangiz, vaʼda bersangiz yoki qaror qilsangiz, ikkinchi harakat hali oldinda. Shuning uchun ularga *to* mos. *-ing* oladigan *enjoy*, *finish* kabi feʼllar esa allaqachon boʻlayotgan narsaga qaraydi. Bu qonun emas, lekin topishga yordam beradi. Soʻroq soʻzlardan keyin ham shu *to* keladi: *I don't know **what to wear**. Can you show me **how to open** this box?*"
      []
      {},
    # enjoy doing, finish doing
    expl
      "en.gram.verb-pattern.ing"
      "verb-ing"
      "short"
      "en"
      "*My father **enjoys cooking**. He doesn't **mind washing** the dishes, too.* After *enjoy, finish, mind, avoid, keep, suggest, give up* the second verb takes *-ing*, without *to*. The time doesn't matter: *He **enjoyed** cooking. He **will enjoy** cooking.* For «no» put *not* before it: *I enjoy **not getting** up early.*"
      ["I enjoy cooking for friends.", "Have you finished eating?"]
      {},
    expl
      "en.gram.verb-pattern.ing"
      "verb-ing"
      "short"
      "ru"
      "*My father **enjoys cooking**. He doesn't **mind washing** the dishes, too.* После *enjoy, finish, mind, avoid, keep, suggest, give up* второй глагол берёт *-ing*, без *to*. Время не важно: *He **enjoyed** cooking. He **will enjoy** cooking.* Отрицание *not* ставим перед ним: *I enjoy **not getting** up early.*"
      ["I enjoy cooking for friends.", "Have you finished eating?"]
      { l1_contrast = "«Закончил есть», «не против подождать»: по-русски везде инфинитив, и рука тянется к *to*. Но *finish, mind, enjoy* берут только *-ing*." },
    expl
      "en.gram.verb-pattern.ing"
      "verb-ing"
      "short"
      "uz"
      "*My father **enjoys cooking**. He doesn't **mind washing** the dishes, too.* *Enjoy, finish, mind, avoid, keep, suggest, give up* dan keyin ikkinchi feʼl *-ing* oladi, *to* siz. Zamonning ahamiyati yoʻq: *He **enjoyed** cooking. He **will enjoy** cooking.* Inkor uchun *not* oldinga qoʻyiladi: *I enjoy **not getting** up early.*"
      ["I enjoy cooking for friends.", "Have you finished eating?"]
      { l1_contrast = "*Ovqatlanishni tugatdim, oʻqishni yaxshi koʻraman*: oʻzbekchadagi *-ish* xuddi *-ing* kabi feʼlni otga aylantiradi. *Finish **eating*** — *ovqatlan**ish**ni tugatmoq*." },
    expl
      "en.gram.verb-pattern.ing"
      "verb-ing"
      "why"
      "en"
      "With *-ing* a verb turns into the name of an activity: *cooking* is a thing you can like, like *music*. You *enjoy music* and you *enjoy cooking*, you *finish your lunch* and you *finish eating*. That is why these verbs don't take *to*: they need a thing, not a direction. Try it as a test: if you can put a noun after the verb, *-ing* is likely. Some verbs take both, with the same meaning: *It started **to rain**. It started **raining**.* *Like* and *love* are the same: *I love **to dance**, I love **dancing***."
      []
      {},
    expl
      "en.gram.verb-pattern.ing"
      "verb-ing"
      "why"
      "ru"
      "С *-ing* глагол становится названием занятия: *cooking* — вещь, которую можно любить, как *music*. Говорят *enjoy music* и *enjoy cooking*, *finish your lunch* и *finish eating*. Поэтому эти глаголы и не берут *to*: им нужен предмет, а не направление. Можно проверить так: если после глагола легко встаёт существительное, скорее всего, нужно *-ing*. Некоторые глаголы берут и то и другое с тем же смыслом: *It started **to rain**. It started **raining**.* Так же ведут себя *like* и *love*: *I love **to dance**, I love **dancing***."
      []
      {},
    expl
      "en.gram.verb-pattern.ing"
      "verb-ing"
      "why"
      "uz"
      "*-ing* bilan feʼl mashgʻulot nomiga aylanadi: *cooking* ni *music* kabi yaxshi koʻrish mumkin. *Enjoy music* va *enjoy cooking*, *finish your lunch* va *finish eating* deyiladi. Shuning uchun bu feʼllar *to* olmaydi: ularga yoʻnalish emas, narsa kerak. Shunday tekshirsa boʻladi: feʼldan keyin ot oson tushsa, ehtimol, *-ing* kerak. Baʼzi feʼllar ikkalasini ham bir xil maʼnoda oladi: *It started **to rain**. It started **raining**.* *Like* va *love* ham shunday: *I love **to dance**, I love **dancing***."
      []
      {},
    # want somebody to do something
    expl
      "en.gram.verb-pattern.object-to"
      "want-object-to"
      "short"
      "en"
      "*The music is loud. I **want you to turn** it down.* I want it, but you do it. The person stands in the middle, and then come *to* and the verb. *Ask, tell, teach, would like* work the same way: *She **asked me to wait**.* Two verbs go without *to*: *It **makes me laugh**. **Let him go**.*"
      ["I want you to listen.", "My parents let me stay up late."]
      {},
    expl
      "en.gram.verb-pattern.object-to"
      "want-object-to"
      "short"
      "ru"
      "*The music is loud. I **want you to turn** it down.* Хочу я, а делаете вы. Человек стоит посередине, потом идут *to* и глагол. Так же устроены *ask, tell, teach, would like*: *She **asked me to wait**.* Два глагола обходятся без *to*: *It **makes me laugh**. **Let him go**.*"
      ["I want you to listen.", "My parents let me stay up late."]
      { l1_contrast = "«Я хочу, чтобы ты пришёл» — ни «чтобы», ни *that* здесь не нужны: *I want you to come*. Человек в форме *me, him, her, them*." },
    expl
      "en.gram.verb-pattern.object-to"
      "want-object-to"
      "short"
      "uz"
      "*The music is loud. I **want you to turn** it down.* Men xohlayman, siz bajarasiz. Odam oʻrtada turadi, keyin *to* va feʼl keladi. *Ask, tell, teach, would like* ham shunday: *She **asked me to wait**.* Ikkita feʼl *to* siz keladi: *It **makes me laugh**. **Let him go**.*"
      ["I want you to listen.", "My parents let me stay up late."]
      { l1_contrast = "*Kelishingni xohlayman*: *-ish-ing-ni* bitta soʻzda. Inglizchada bu boʻlaklarga ajraladi: *want + you + to come*." },
    expl
      "en.gram.verb-pattern.object-to"
      "want-object-to"
      "why"
      "en"
      "Many languages make a second sentence here: «I want that you come». English doesn't open one. It keeps a single sentence, and the other person becomes the object of the first verb: *I want **you***. That is why we say *him* and *me*, not *he* and *I*: *I want **him** to come*. Then *to come* tells what is wanted from him. *Make* and *let* are very old and very common, and they have kept the older pattern without *to*. *Help* accepts both: *Can you help me **carry** this box? Can you help me **to carry** it?*"
      []
      {},
    expl
      "en.gram.verb-pattern.object-to"
      "want-object-to"
      "why"
      "ru"
      "Многие языки строят здесь вторую фразу: «я хочу, чтобы ты пришёл». Английский её не открывает. Фраза одна, а другой человек становится дополнением первого глагола: *I want **you***. Поэтому говорят *him* и *me*, а не *he* и *I*: *I want **him** to come*. А *to come* объясняет, чего от него хотят. *Make* и *let* очень старые и частые, они сохранили прежний образец без *to*. *Help* принимает оба варианта: *Can you help me **carry** this box? Can you help me **to carry** it?*"
      []
      {},
    expl
      "en.gram.verb-pattern.object-to"
      "want-object-to"
      "why"
      "uz"
      "Koʻp tillar bu yerda ikkinchi gap tuzadi: «kelishingni xohlayman». Ingliz tili uni ochmaydi. Gap bitta, boshqa odam esa birinchi feʼlning toʻldiruvchisiga aylanadi: *I want **you***. Shuning uchun *he* va *I* emas, *him* va *me* deyiladi: *I want **him** to come*. *To come* esa undan nima kutilayotganini aytadi. *Make* va *let* juda eski va koʻp ishlatiladi, ular *to* siz eski shaklni saqlab qolgan. *Help* ikkalasini ham qabul qiladi: *Can you help me **carry** this box? Can you help me **to carry** it?*"
      []
      {},
    # good at doing, without doing
    expl
      "en.gram.verb-pattern.preposition-ing"
      "preposition-ing"
      "short"
      "en"
      "*Timur is **good at cooking**. He left **without saying** goodbye.* After a small word such as *at, in, of, for, about, without, before, after* a verb always takes *-ing*. There are no exceptions. In *look forward to* the word *to* is a preposition as well: *I'm looking forward **to seeing** you.*"
      ["She's good at drawing.", "He left without saying goodbye."]
      {},
    expl
      "en.gram.verb-pattern.preposition-ing"
      "preposition-ing"
      "short"
      "ru"
      "*Timur is **good at cooking**. He left **without saying** goodbye.* После предлога (*at, in, of, for, about, without, before, after*) глагол всегда берёт *-ing*. Исключений нет. В *look forward to* слово *to* — тоже предлог: *I'm looking forward **to seeing** you.*"
      ["She's good at drawing.", "He left without saying goodbye."]
      { l1_contrast = "«Не сказав», «перед тем как уйти», «интересуюсь тем, чтобы…»: по-русски три разные конструкции. В английском одна: предлог + *-ing*: *without saying, before leaving, interested in learning*." },
    expl
      "en.gram.verb-pattern.preposition-ing"
      "preposition-ing"
      "short"
      "uz"
      "*Timur is **good at cooking**. He left **without saying** goodbye.* *At, in, of, for, about, without, before, after* kabi predloglardan keyin feʼl doim *-ing* oladi. Istisno yoʻq. *Look forward to* dagi *to* ham predlog: *I'm looking forward **to seeing** you.*"
      ["She's good at drawing.", "He left without saying goodbye."]
      { l1_contrast = "*Aytmasdan, ketishdan oldin, chizishga usta*: oʻzbekchada feʼl *-ish* yoki *-masdan* oladi. Inglizchada hammasi bitta: predlog + *-ing*." },
    expl
      "en.gram.verb-pattern.preposition-ing"
      "preposition-ing"
      "why"
      "en"
      "A preposition needs a thing after it: *good at **maths***, *without **sugar***. A verb is not a thing until it gets *-ing*, and then it fits the same place: *good at **swimming***, *without **stopping***. English has two words *to*. One belongs to the verb, *I want to go*, and nothing but a verb can follow it. The other is a preposition, *I go to **work***. The test is a noun: we say *look forward to the **weekend***, so it is the preposition, and the verb takes *-ing*. *By* tells how: *You learn **by making** mistakes.*"
      []
      {},
    expl
      "en.gram.verb-pattern.preposition-ing"
      "preposition-ing"
      "why"
      "ru"
      "Предлогу после себя нужен предмет: *good at **maths***, *without **sugar***. Глагол становится предметом, только получив *-ing*, и тогда встаёт на то же место: *good at **swimming***, *without **stopping***. В английском два слова *to*. Одно принадлежит глаголу, *I want to go*, и за ним может стоять только глагол. Другое — предлог, *I go to **work***. Проверка — существительное: мы говорим *look forward to the **weekend***, значит, это предлог и глагол берёт *-ing*. *By* отвечает на вопрос «каким способом»: *You learn **by making** mistakes.*"
      []
      {},
    expl
      "en.gram.verb-pattern.preposition-ing"
      "preposition-ing"
      "why"
      "uz"
      "Predlogdan keyin narsa kerak: *good at **maths***, *without **sugar***. Feʼl faqat *-ing* olganda narsaga aylanadi va oʻsha joyga tushadi: *good at **swimming***, *without **stopping***. Ingliz tilida ikkita *to* bor. Biri feʼlga tegishli, *I want to go*, undan keyin faqat feʼl keladi. Ikkinchisi predlog, *I go to **work***. Ot bilan tekshiramiz: *look forward to the **weekend*** deymiz, demak, bu predlog va feʼl *-ing* oladi. *By* qanday usulda ekanini aytadi: *You learn **by making** mistakes.*"
      []
      {},
    # to and for: what for?
    expl
      "en.gram.verb-pattern.purpose"
      "purpose-to-for"
      "short"
      "en"
      "*I went to the shop **to buy** some bread. I went to the shop **for some bread**.* Both say why. Before a verb we use *to*, before a thing *for*. They never stand together: not *for to buy*, and not *for buy*."
      ["I came here to study.", "We stopped for a coffee."]
      {},
    expl
      "en.gram.verb-pattern.purpose"
      "purpose-to-for"
      "short"
      "ru"
      "*I went to the shop **to buy** some bread. I went to the shop **for some bread**.* Обе фразы говорят зачем. Перед глаголом стоит *to*, перед предметом — *for*. Вместе они не встречаются: ни *for to buy*, ни *for buy*."
      ["I came here to study.", "We stopped for a coffee."]
      { l1_contrast = "«Чтобы купить» — просто *to buy*, отдельного слова для «чтобы» не нужно. «За хлебом», «на каникулы» — *for bread, for a holiday*." },
    expl
      "en.gram.verb-pattern.purpose"
      "purpose-to-for"
      "short"
      "uz"
      "*I went to the shop **to buy** some bread. I went to the shop **for some bread**.* Ikkalasi ham nima uchunligini aytadi. Feʼl oldida *to*, narsa oldida *for* turadi. Ular birga kelmaydi: *for to buy* ham, *for buy* ham emas."
      ["I came here to study.", "We stopped for a coffee."]
      { l1_contrast = "*Sotib olish uchun*, *non uchun*: oʻzbekchada ikkalasida ham *uchun*. Inglizchada feʼl bilan *to*, ot bilan *for*." },
    expl
      "en.gram.verb-pattern.purpose"
      "purpose-to-for"
      "why"
      "en"
      "*To* looks forward to an action that isn't done yet, as in *want to go*: you go to the shop, and the buying is still ahead. *For* points at a thing you will get or have: *for bread, for a holiday, for work*. There is one place where *for* meets a verb with *-ing*: when we say what a tool usually does. *This knife is **for cutting** bread.* That isn't one trip with one aim, it is the job of the knife. In a formal text *in order to* means the same as *to*: *They met **in order to discuss** the plan.*"
      []
      {},
    expl
      "en.gram.verb-pattern.purpose"
      "purpose-to-for"
      "why"
      "ru"
      "*To* смотрит вперёд, на действие, которого ещё не было, как в *want to go*: вы идёте в магазин, а покупка впереди. *For* указывает на предмет, который вы получите: *for bread, for a holiday, for work*. Есть одно место, где *for* встречается с глаголом на *-ing*: когда говорят, для чего вообще служит вещь. *This knife is **for cutting** bread.* Это не одна поездка с одной целью, а работа ножа. В официальном тексте вместо *to* бывает *in order to*: *They met **in order to discuss** the plan.*"
      []
      {},
    expl
      "en.gram.verb-pattern.purpose"
      "purpose-to-for"
      "why"
      "uz"
      "*To* oldinga, hali boʻlmagan harakatga qaraydi, *want to go* dagi kabi: doʻkonga borasiz, sotib olish esa oldinda. *For* oladigan narsangizni koʻrsatadi: *for bread, for a holiday, for work*. *For* *-ing* li feʼl bilan bitta joyda uchraydi: buyum umuman nima uchun kerakligini aytganda. *This knife is **for cutting** bread.* Bu bir maqsadli bitta safar emas, pichoqning vazifasi. Rasmiy matnda *to* oʻrnida *in order to* ham boʻladi: *They met **in order to discuss** the plan.*"
      []
      {},
    # bored and boring
    expl
      "en.gram.adjective.ed-ing"
      "adjective-ed-ing"
      "short"
      "en"
      "*The film was **boring**, so we were **bored**.* *Boring* tells what the film is like. *Bored* tells how we feel. The thing gives the feeling: *-ing*. The person gets it: *-ed*. *An **exciting** match, **excited** fans. A **tiring** day, **tired** feet.*"
      ["The lesson was boring, so I was bored.", "I'm interested in history."]
      {},
    expl
      "en.gram.adjective.ed-ing"
      "adjective-ed-ing"
      "short"
      "ru"
      "*The film was **boring**, so we were **bored**.* *Boring* говорит, какой фильм. *Bored* говорит, что чувствуем мы. Вещь вызывает чувство: *-ing*. Человек его испытывает: *-ed*. *An **exciting** match, **excited** fans. A **tiring** day, **tired** feet.*"
      ["The lesson was boring, so I was bored.", "I'm interested in history."]
      { l1_contrast = "«Мне скучно» — *I'm bored*, а не *I'm boring*. «Мне интересно» — *I'm interested*, «это интересно» — *it's interesting*. Русское «мне» почти всегда ведёт к *-ed*." },
    expl
      "en.gram.adjective.ed-ing"
      "adjective-ed-ing"
      "short"
      "uz"
      "*The film was **boring**, so we were **bored**.* *Boring* film qandayligini aytadi. *Bored* biz nima his qilayotganimizni aytadi. Narsa hisni uygʻotadi: *-ing*. Odam uni his qiladi: *-ed*. *An **exciting** match, **excited** fans. A **tiring** day, **tired** feet.*"
      ["The lesson was boring, so I was bored.", "I'm interested in history."]
      { l1_contrast = "*Zerikdim* — *I'm bored*, *zerikarli* — *boring*. *Charchadim* — *tired*, *charchatadigan* — *tiring*. *-arli* va *-adigan* *-ing* ga toʻgʻri keladi." },
    expl
      "en.gram.adjective.ed-ing"
      "adjective-ed-ing"
      "why"
      "en"
      "Both words come from a verb. *The film **bores** us*: the film acts, so it is *boring*, like *running water*, the water that runs. We don't act, something is done to us: we are *bored*, like *a broken window*. A person can have either ending, and the meaning changes a lot. *He is bored*: he wants to go home. *He is **boring***: other people want to go home when he talks. So *I'm boring* is a sad thing to say about yourself. The prepositions help too: *interested **in**, tired **of**, surprised **at**, worried **about*** always go with *-ed*."
      []
      {},
    expl
      "en.gram.adjective.ed-ing"
      "adjective-ed-ing"
      "why"
      "ru"
      "Оба слова выросли из глагола. *The film **bores** us*: действует фильм, поэтому он *boring*, как *running water* — вода, которая бежит. Мы не действуем, что-то делают с нами: мы *bored*, как *a broken window*. У человека бывает любое из двух окончаний, и смысл сильно меняется. *He is bored*: он хочет домой. *He is **boring***: домой хотят те, кто его слушает. Так что *I'm boring* — грустные слова о себе. Подсказывают и предлоги: *interested **in**, tired **of**, surprised **at**, worried **about*** идут только с *-ed*."
      []
      {},
    expl
      "en.gram.adjective.ed-ing"
      "adjective-ed-ing"
      "why"
      "uz"
      "Ikkala soʻz ham feʼldan chiqqan. *The film **bores** us*: film harakat qiladi, shuning uchun u *boring*, *running water* — oqayotgan suv kabi. Biz harakat qilmaymiz, bizga taʼsir qilinadi: biz *bored*, *a broken window* kabi. Odamda ikkala qoʻshimcha ham boʻladi, maʼno esa juda oʻzgaradi. *He is bored*: u uyga ketgisi keladi. *He is **boring***: uni tinglayotganlar uyga ketgisi keladi. Demak, *I'm boring* — oʻzingiz haqingizda gʻamgin gap. Predloglar ham yordam beradi: *interested **in**, tired **of**, surprised **at**, worried **about*** faqat *-ed* bilan keladi."
      []
      {},
  ],
} | s.File
