# CEFR A2 core, batch 10: explanations (docs/02, «Объяснение»).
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
    # the man who, the book that
    expl
      "en.gram.relative.who-which-that"
      "relative-who-which"
      "short"
      "en"
      "*I know a girl. She speaks five languages. → I know a girl **who speaks** five languages.* *Who* joins two sentences and takes the place of *she*. For people we use *who*, for things *which*, and *that* is good for both: *the bus **that** goes to the airport*. These words come right after the person or the thing."
      ["The girl who sits next to me is from Khiva.", "I've lost the pen that you gave me."]
      {},
    expl
      "en.gram.relative.who-which-that"
      "relative-who-which"
      "short"
      "ru"
      "*I know a girl. She speaks five languages. → I know a girl **who speaks** five languages.* *Who* соединяет две фразы и встаёт на место *she*. О людях говорим *who*, о предметах — *which*, а *that* годится для тех и других: *the bus **that** goes to the airport*. Эти слова стоят сразу после человека или предмета."
      ["The girl who sits next to me is from Khiva.", "I've lost the pen that you gave me."]
      { l1_contrast = "«Всё, что я знаю» — *everything **that** I know*, а не *what*. «Который» — *who* о людях и *which* о предметах, а рода у них нет." },
    expl
      "en.gram.relative.who-which-that"
      "relative-who-which"
      "short"
      "uz"
      "*I know a girl. She speaks five languages. → I know a girl **who speaks** five languages.* *Who* ikki gapni ulaydi va *she* oʻrniga turadi. Odamlar haqida *who*, narsalar haqida *which*, *that* esa ikkalasiga ham yaraydi: *the bus **that** goes to the airport*. Bu soʻzlar odam yoki narsadan keyin darrov keladi."
      ["The girl who sits next to me is from Khiva.", "I've lost the pen that you gave me."]
      { l1_contrast = "*Beshta til biladigan qiz*: oʻzbekchada tushuntirish otdan oldin turadi. Inglizchada keyin: *a girl **who speaks** five languages*." },
    expl
      "en.gram.relative.who-which-that"
      "relative-who-which"
      "why"
      "en"
      "These clauses answer the question *which one?* There are many buses, but *the bus **that goes to the airport*** is only one of them. The clause comes after the noun, because English likes to name the thing first and explain later. The verb agrees with the thing, not with *who*: *a man who **works**, people who **work***. *What* is not one of these words: it already has the thing inside, *what you said = the thing **that** you said*. So after *everything, nothing, all* we take *that*: *everything **that** I know*."
      []
      {},
    expl
      "en.gram.relative.who-which-that"
      "relative-who-which"
      "why"
      "ru"
      "Такие придаточные отвечают на вопрос «который?». Автобусов много, но *the bus **that goes to the airport*** — только один из них. Придаточное идёт после существительного: английский любит сначала назвать предмет, а потом объяснить. Глагол согласуется с предметом, а не со словом *who*: *a man who **works**, people who **work***. *What* сюда не относится: в нём предмет уже внутри, *what you said = the thing **that** you said*. Поэтому после *everything, nothing, all* берём *that*: *everything **that** I know*."
      []
      {},
    expl
      "en.gram.relative.who-which-that"
      "relative-who-which"
      "why"
      "uz"
      "Bunday gaplar «qaysi?» savoliga javob beradi. Avtobus koʻp, lekin *the bus **that goes to the airport*** ulardan faqat bittasi. Ergash gap otdan keyin keladi: ingliz tili avval narsani aytib, keyin tushuntirishni yaxshi koʻradi. Feʼl *who* ga emas, otga moslashadi: *a man who **works**, people who **work***. *What* bu soʻzlardan emas: uning ichida narsa bor, *what you said = the thing **that** you said*. Shuning uchun *everything, nothing, all* dan keyin *that* olamiz: *everything **that** I know*."
      []
      {},
    # the film (that) we saw
    expl
      "en.gram.relative.omission"
      "relative-omission"
      "short"
      "en"
      "*The film **we saw** was boring. The man **who lives** here is a pilot.* Look at the word after the gap. If a new person comes, *we, you, my sister*, then *that* isn't necessary: *the film (that) we saw*. If a verb comes at once, *who* must stay: *the man **who** lives*. And no *it* at the end: *the film we saw*, not *we saw it*."
      ["The cake you made was delicious.", "The woman who called didn't leave her name."]
      {},
    expl
      "en.gram.relative.omission"
      "relative-omission"
      "short"
      "ru"
      "*The film **we saw** was boring. The man **who lives** here is a pilot.* Посмотрите, что идёт дальше. Если новый человек, *we, you, my sister*, то *that* не обязательно: *the film (that) we saw*. Если сразу глагол, *who* остаётся: *the man **who** lives*. И никакого *it* в конце: *the film we saw*, а не *we saw it*."
      ["The cake you made was delicious.", "The woman who called didn't leave her name."]
      { l1_contrast = "По-русски «который» пропускать нельзя: «фильм, **который** мы смотрели». В английском чаще говорят без него: *the film we saw*." },
    expl
      "en.gram.relative.omission"
      "relative-omission"
      "short"
      "uz"
      "*The film **we saw** was boring. The man **who lives** here is a pilot.* Keyin nima kelishiga qarang. Yangi odam kelsa, *we, you, my sister*, *that* shart emas: *the film (that) we saw*. Darrov feʼl kelsa, *who* qoladi: *the man **who** lives*. Oxirida *it* ham kerak emas: *we saw it* emas, *the film we saw*."
      ["The cake you made was delicious.", "The woman who called didn't leave her name."]
      { l1_contrast = "*Biz koʻrgan film* — *the film we saw*. Oʻzbekchada ham bogʻlovchi soʻz yoʻq, faqat tartib teskari." },
    expl
      "en.gram.relative.omission"
      "relative-omission"
      "why"
      "en"
      "The listener must see where the clause begins. In *the film we saw* two nouns or pronouns stand side by side, *film* and *we*, and that is already a signal: here is a new subject. In *the man lives here is a pilot* there is no such signal. The listener takes *lives* for the main verb and gets lost, so *who* can't go. The missing *it* has the same logic: the thing has been named at the start and holds that place. A preposition stays where it was, at the end: *the chair you're sitting **on**, the friend I told you **about***."
      []
      {},
    expl
      "en.gram.relative.omission"
      "relative-omission"
      "why"
      "ru"
      "Слушатель должен видеть, где начинается придаточное. В *the film we saw* рядом стоят два имени, *film* и *we*, и это уже сигнал: здесь новое подлежащее. В *the man lives here is a pilot* сигнала нет. Слушатель примет *lives* за главный глагол и запутается, поэтому *who* убрать нельзя. С *it* та же логика: предмет уже назван в начале и занимает это место. Предлог остаётся там, где был, в конце: *the chair you're sitting **on**, the friend I told you **about***."
      []
      {},
    expl
      "en.gram.relative.omission"
      "relative-omission"
      "why"
      "uz"
      "Tinglovchi ergash gap qayerdan boshlanishini koʻrishi kerak. *The film we saw* da ikki nom yonma-yon turadi, *film* va *we*, shuning oʻzi signal: bu yerda yangi ega. *The man lives here is a pilot* da bunday signal yoʻq. Tinglovchi *lives* ni asosiy feʼl deb oʻylab adashadi, shuning uchun *who* ni olib tashlab boʻlmaydi. *It* bilan ham shu: narsa boshida aytilgan va oʻsha joyni egallagan. Predlog oʻz joyida, oxirida qoladi: *the chair you're sitting **on**, the friend I told you **about***."
      []
      {},
    # the house where, the man whose
    expl
      "en.gram.relative.where-whose"
      "relative-where-whose"
      "short"
      "en"
      "*This is the house. I was born **there**. → This is the house **where** I was born.* *Where* takes the place of *there*. *I have a neighbour. **His** dog sings. → I have a neighbour **whose** dog sings.* *Whose* takes the place of *his, her, their*, and the noun comes at once: *whose **dog***, without *the*."
      ["That's the school where I met Laylo.", "I know a man whose son is a pilot."]
      {},
    expl
      "en.gram.relative.where-whose"
      "relative-where-whose"
      "short"
      "ru"
      "*This is the house. I was born **there**. → This is the house **where** I was born.* *Where* встаёт на место *there*. *I have a neighbour. **His** dog sings. → I have a neighbour **whose** dog sings.* *Whose* встаёт на место *his, her, their*, и сразу за ним существительное: *whose **dog***, без *the*."
      ["That's the school where I met Laylo.", "I know a man whose son is a pilot."]
      { l1_contrast = "«Дом, где я живу» — *the house where I live*. «Человек, чья собака…» — *a man whose dog…*: порядок такой же, как в русском." },
    expl
      "en.gram.relative.where-whose"
      "relative-where-whose"
      "short"
      "uz"
      "*This is the house. I was born **there**. → This is the house **where** I was born.* *Where* *there* oʻrniga turadi. *I have a neighbour. **His** dog sings. → I have a neighbour **whose** dog sings.* *Whose* *his, her, their* oʻrniga turadi, undan keyin darrov ot keladi: *whose **dog***, *the* siz."
      ["That's the school where I met Laylo.", "I know a man whose son is a pilot."]
      { l1_contrast = "*Men yashaydigan uy* — *the house where I live*. *Iti qoʻshiq aytadigan qoʻshni* — *a neighbour whose dog sings*: *-i* oʻrnida *whose*." },
    expl
      "en.gram.relative.where-whose"
      "relative-where-whose"
      "why"
      "en"
      "The word depends on the job, not on the noun. *The house* is a place, but look: *the house **where** we live*, we live **there**; *the house **that** we bought*, we bought **it**; *the house **that** stands on the hill*, **it** stands. So ask what you would say in a separate sentence: *there*, *it* or *his*. Instead of *where* you can keep the preposition: *the house we live **in***. But not both: *where* already has *in* inside. *Whose* and *who's* sound the same: *who's* is *who is* or *who has*."
      []
      {},
    expl
      "en.gram.relative.where-whose"
      "relative-where-whose"
      "why"
      "ru"
      "Слово зависит от роли, а не от существительного. *The house* — место, но смотрите: *the house **where** we live*, живём **там**; *the house **that** we bought*, купили **его**; *the house **that** stands on the hill*, **он** стоит. Спросите себя, что было бы в отдельной фразе: *there*, *it* или *his*. Вместо *where* можно оставить предлог: *the house we live **in***. Но не вместе: в *where* предлог уже есть. *Whose* и *who's* звучат одинаково: *who's* — это *who is* или *who has*."
      []
      {},
    expl
      "en.gram.relative.where-whose"
      "relative-where-whose"
      "why"
      "uz"
      "Soʻz otga emas, vazifaga bogʻliq. *The house* joy, lekin qarang: *the house **where** we live*, **u yerda** yashaymiz; *the house **that** we bought*, **uni** sotib oldik; *the house **that** stands on the hill*, **u** turibdi. Alohida gapda nima boʻlardi deb soʻrang: *there*, *it* yoki *his*. *Where* oʻrnida predlogni qoldirsa ham boʻladi: *the house we live **in***. Lekin birga emas: *where* ning ichida *in* bor. *Whose* va *who's* bir xil eshitiladi: *who's* — *who is* yoki *who has*."
      []
      {},
    # because, so, although
    expl
      "en.gram.linking.although-because-so"
      "although-because-so"
      "short"
      "en"
      "*It was raining, **so** we stayed at home. We stayed at home **because** it was raining. **Although** it was raining, we went out.* *So* leads to the result. *Because* gives the reason. *Although* says: you expect one thing, and the opposite happens. One of these words is enough for two parts: not *although … but*, not *because … so*."
      ["Although it was late, the shop was open.", "She was ill, so she stayed at home."]
      {},
    expl
      "en.gram.linking.although-because-so"
      "although-because-so"
      "short"
      "ru"
      "*It was raining, **so** we stayed at home. We stayed at home **because** it was raining. **Although** it was raining, we went out.* *So* ведёт к результату. *Because* даёт причину. *Although* говорит: ждёшь одного, а выходит обратное. На две части хватает одного такого слова: ни *although … but*, ни *because … so*."
      ["Although it was late, the shop was open.", "She was ill, so she stayed at home."]
      { l1_contrast = "«Хотя шёл дождь, **но** мы вышли», «так как он болен, **то**…»: русский терпит второе слово. Английский — нет." },
    expl
      "en.gram.linking.although-because-so"
      "although-because-so"
      "short"
      "uz"
      "*It was raining, **so** we stayed at home. We stayed at home **because** it was raining. **Although** it was raining, we went out.* *So* natijaga olib boradi. *Because* sababni beradi. *Although* aytadiki: bir narsa kutasan, teskarisi boʻladi. Ikki qismga bunday soʻzdan bittasi yetadi: *although … but* ham, *because … so* ham emas."
      ["Although it was late, the shop was open.", "She was ill, so she stayed at home."]
      { l1_contrast = "*Yomgʻir yogʻsa ham, lekin chiqdik*: oʻzbekchada *lekin* qoʻshilishi mumkin. Inglizchada *although* boʻlsa, *but* kerak emas." },
    expl
      "en.gram.linking.although-because-so"
      "although-because-so"
      "why"
      "en"
      "A link word is a hook, and two parts need one hook. *Although* hangs the first part on the second, *but* hangs the second on the first. With both, English gets a sentence with two hooks and nothing to hold them. So choose: *Although he was tired, he helped us* or *He was tired, **but** he helped us*. *Despite* and *in spite of* mean the same as *although*, but they are prepositions, so a noun or *-ing* follows: ***despite the rain***, *in spite of **being** tired*, not *despite it rained*. Note that *despite* has no *of*."
      []
      {},
    expl
      "en.gram.linking.although-because-so"
      "although-because-so"
      "why"
      "ru"
      "Союз — это крючок, и двум частям нужен один. *Although* цепляет первую часть ко второй, *but* — вторую к первой. С обоими получается фраза с двумя крючками, которым не за что держаться. Поэтому выбирайте: *Although he was tired, he helped us* или *He was tired, **but** he helped us*. *Despite* и *in spite of* значат то же, что *although*, но это предлоги, и за ними идёт существительное или *-ing*: ***despite the rain***, *in spite of **being** tired*, а не *despite it rained*. У *despite* нет *of*."
      []
      {},
    expl
      "en.gram.linking.although-because-so"
      "although-because-so"
      "why"
      "uz"
      "Bogʻlovchi — ilgak, ikki qismga bitta ilgak kerak. *Although* birinchi qismni ikkinchisiga, *but* ikkinchisini birinchisiga iladi. Ikkalasi boʻlsa, gapda ikkita ilgak bor-u, ularni ushlaydigan narsa yoʻq. Shuning uchun tanlang: *Although he was tired, he helped us* yoki *He was tired, **but** he helped us*. *Despite* va *in spite of* *although* bilan bir maʼnoda, lekin ular predlog, shuning uchun keyin ot yoki *-ing* keladi: ***despite the rain***, *in spite of **being** tired*, *despite it rained* emas. *Despite* da *of* yoʻq."
      []
      {},
    # so good, such a good book
    expl
      "en.gram.linking.so-such"
      "so-such"
      "short"
      "en"
      "*The dog is **so big**! It's **such a big dog**!* Look for a noun. Without one we say *so*: *so big, so quickly*. With one we say *such*: *such a big dog, such nice people*. *A* stands after *such*: *such **a** good idea*. Both can go on: *It was **so cold that** the river froze.*"
      ["You're so kind!", "It was such a long day."]
      {},
    expl
      "en.gram.linking.so-such"
      "so-such"
      "short"
      "ru"
      "*The dog is **so big**! It's **such a big dog**!* Ищите существительное. Без него говорим *so*: *so big, so quickly*. С ним — *such*: *such a big dog, such nice people*. *A* стоит после *such*: *such **a** good idea*. Обе фразы можно продолжить: *It was **so cold that** the river froze.*"
      ["You're so kind!", "It was such a long day."]
      { l1_contrast = "«Такой»: *such a* — если дальше предмет («такой хороший день»), *so* — если предмета нет («день такой хороший»)." },
    expl
      "en.gram.linking.so-such"
      "so-such"
      "short"
      "uz"
      "*The dog is **so big**! It's **such a big dog**!* Otni qidiring. Ot boʻlmasa, *so*: *so big, so quickly*. Ot boʻlsa, *such*: *such a big dog, such nice people*. *A* *such* dan keyin turadi: *such **a** good idea*. Ikkalasini ham davom ettirsa boʻladi: *It was **so cold that** the river froze.*"
      ["You're so kind!", "It was such a long day."]
      { l1_contrast = "*Shunday katta it* — *such a big dog*, *it shunday katta* — *the dog is so big*. Oʻzbekchada *shunday* bitta, inglizchada otga qarang." },
    expl
      "en.gram.linking.so-such"
      "so-such"
      "why"
      "en"
      "*So* belongs to the quality, *such* belongs to the thing. In *so big* the word makes *big* stronger. In *such a big dog* it points at the whole thing, a dog of this kind, so it stands in front of everything, even before *a*. Therefore *weather, news, food* take *such* without *a*, because we don't count them: *such bad **weather***. There is one exception, and it is a useful one: with *much, many, few, little* we always say *so*, although a noun follows: *so **many** people, so **much** noise*. A result can follow with *that* or without it."
      []
      {},
    expl
      "en.gram.linking.so-such"
      "so-such"
      "why"
      "ru"
      "*So* относится к качеству, *such* — к предмету. В *so big* слово усиливает *big*. В *such a big dog* оно указывает на целое, на такую вот собаку, поэтому стоит впереди всего, даже перед *a*. *Weather, news, food* берут *such* без *a*, ведь мы их не считаем: *such bad **weather***. Есть одно полезное исключение: с *much, many, few, little* всегда *so*, хотя дальше идёт существительное: *so **many** people, so **much** noise*. Результат можно присоединить с *that* или без него."
      []
      {},
    expl
      "en.gram.linking.so-such"
      "so-such"
      "why"
      "uz"
      "*So* sifatga, *such* narsaga tegishli. *So big* da soʻz *big* ni kuchaytiradi. *Such a big dog* da butun narsani, shunday itni koʻrsatadi, shuning uchun hammasidan, hatto *a* dan ham oldin turadi. *Weather, news, food* *such* ni *a* siz oladi, chunki ularni sanamaymiz: *such bad **weather***. Bitta foydali istisno bor: *much, many, few, little* bilan ot kelsa ham doim *so*: *so **many** people, so **much** noise*. Natijani *that* bilan ham, usiz ham ulasa boʻladi."
      []
      {},
    # it's cold, isn't it?
    expl
      "en.gram.question.tags"
      "question-tags"
      "short"
      "en"
      "*It**'s** cold, **isn't it**? You **can** swim, **can't you**? Laylo **works** here, **doesn't she**?* The tag takes the first verb of the sentence and turns it round. If there is only an ordinary verb, *do, does, did* help. After a sentence with *not* the tag is without *not*: *You **aren't** tired, **are you**?*"
      ["You're from Tashkent, aren't you?", "She doesn't smoke, does she?"]
      {},
    expl
      "en.gram.question.tags"
      "question-tags"
      "short"
      "ru"
      "*It**'s** cold, **isn't it**? You **can** swim, **can't you**? Laylo **works** here, **doesn't she**?* Хвостик берёт первый глагол фразы и переворачивает его. Если есть только обычный глагол, помогают *do, does, did*. После фразы с *not* хвостик без *not*: *You **aren't** tired, **are you**?*"
      ["You're from Tashkent, aren't you?", "She doesn't smoke, does she?"]
      { l1_contrast = "Русское «не так ли», «правда» годится для любой фразы. В английском хвостик каждый раз другой: *isn't it, don't you, can't she*." },
    expl
      "en.gram.question.tags"
      "question-tags"
      "short"
      "uz"
      "*It**'s** cold, **isn't it**? You **can** swim, **can't you**? Laylo **works** here, **doesn't she**?* Oxiridagi qisqa savol gapning birinchi feʼlini olib, teskari qiladi. Faqat oddiy feʼl boʻlsa, *do, does, did* yordam beradi. *Not* li gapdan keyin savol *not* siz: *You **aren't** tired, **are you**?*"
      ["You're from Tashkent, aren't you?", "She doesn't smoke, does she?"]
      { l1_contrast = "Oʻzbekcha *shunday emasmi* yoki *-a* hamma gapga yaraydi. Inglizchada har safar boshqa: *isn't it, don't you, can't she*." },
    expl
      "en.gram.question.tags"
      "question-tags"
      "why"
      "en"
      "The tag isn't really a question about facts. It says: «I think so, and you?» The voice shows how sure you are. If it falls, *It's a lovely day, isn't it?*, you only want a yes. If it rises, *You've locked the door, haven't you?*, you are not so sure. The balance of plus and minus keeps both answers open: I say yes, but leave a small door for no. Answer the fact, not the words: *You don't eat meat, do you? — **No**, I don't.* A few tags are special: *I'm late, **aren't I**? Let's go, **shall we**?*"
      []
      {},
    expl
      "en.gram.question.tags"
      "question-tags"
      "why"
      "ru"
      "Хвостик — не совсем вопрос о фактах. Он говорит: «мне кажется так, а вам?» Голос показывает, насколько вы уверены. Если он падает, *It's a lovely day, isn't it?*, вы ждёте только согласия. Если поднимается, *You've locked the door, haven't you?*, вы не так уверены. Равновесие плюса и минуса оставляет место для обоих ответов: я говорю «да», но приоткрываю дверь для «нет». Отвечайте на факт, а не на слова: *You don't eat meat, do you? — **No**, I don't.* Есть особые хвостики: *I'm late, **aren't I**? Let's go, **shall we**?*"
      []
      {},
    expl
      "en.gram.question.tags"
      "question-tags"
      "why"
      "uz"
      "Bu qisqa savol faktlar haqidagi savol emas. U aytadiki: «menimcha shunday, sizningcha-chi?» Ishonchingiz ovozdan bilinadi. Ovoz pasaysa, *It's a lovely day, isn't it?*, faqat rozilik kutasiz. Koʻtarilsa, *You've locked the door, haven't you?*, unchalik ishonchingiz yoʻq. Musbat va manfiy muvozanati ikkala javobga joy qoldiradi: «ha» deyman, lekin «yoʻq» uchun eshikni qiya ochiq tutaman. Soʻzlarga emas, faktga javob bering: *You don't eat meat, do you? — **No**, I don't.* Alohida shakllar ham bor: *I'm late, **aren't I**? Let's go, **shall we**?*"
      []
      {},
  ],
} | s.File
