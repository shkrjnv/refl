# CEFR A2 core, batch 2: explanations (docs/02, «Объяснение»).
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
    # mine, yours, hers
    expl "en.gram.possessive.pronouns" "possessive-pronouns" "short" "en"
      "*This is **my** bag. This bag is **mine**.* Before a thing we say *my*. When the thing is already clear and we don't name it again, *mine*: *yours, his, hers, ours, theirs*. There is no apostrophe in any of them."
      ["Is this your pen? — No, it's hers.", "Your room is bigger than mine."]
      {},
    expl "en.gram.possessive.pronouns" "possessive-pronouns" "short" "ru"
      "*This is **my** bag. This bag is **mine**.* Перед вещью — *my*. Когда вещь уже названа и повторять её не нужно — *mine*: *yours, his, hers, ours, theirs*. Апострофа ни в одном из них нет."
      ["Is this your pen? — No, it's hers.", "Your room is bigger than mine."]
      { l1_contrast = "В русском одно слово на оба случая: «моя сумка» и «сумка моя». В английском их два: *my bag* и *the bag is mine*." },
    expl "en.gram.possessive.pronouns" "possessive-pronouns" "short" "uz"
      "*This is **my** bag. This bag is **mine**.* Narsa oldidan *my* keladi. Narsa aytib boʻlingan va uni takrorlash kerak boʻlmasa, *mine*: *yours, his, hers, ours, theirs*. Ularning hech birida apostrof yoʻq."
      ["Is this your pen? — No, it's hers.", "Your room is bigger than mine."]
      { l1_contrast = "Oʻzbekchada farq bor: *mening sumkam* va *sumka meniki*. Inglizchada ham xuddi shunday: *my bag* va *the bag is mine*." },
    expl "en.gram.possessive.pronouns" "possessive-pronouns" "why" "en"
      "*Mine* is two words in one: *my* + the thing. *Your phone is new, **mine** is old* means *my phone is old*. That is why no noun can follow it: the noun is already inside, and in *mine phone* it would be there twice. Almost all of them are made the same way, with *-s*: *her → hers, our → ours, their → theirs*. *His* already ends in *-s* and doesn't change. *A friend of mine* works by the same idea: one friend out of my friends."
      []
      {},
    expl "en.gram.possessive.pronouns" "possessive-pronouns" "why" "ru"
      "*Mine* — это два слова в одном: *my* и сама вещь. *Your phone is new, **mine** is old* значит *my phone is old*. Поэтому существительное после него не ставят: оно уже внутри, и говорят *my phone*, а не *mine phone*. Почти все формы строятся одинаково, через *-s*: *her → hers, our → ours, their → theirs*. *His* уже оканчивается на *-s* и не меняется. На той же мысли держится *a friend of mine*: один из моих друзей."
      []
      {},
    expl "en.gram.possessive.pronouns" "possessive-pronouns" "why" "uz"
      "*Mine* — bitta soʻzda ikkita soʻz: *my* va narsaning oʻzi. *Your phone is new, **mine** is old* degani *my phone is old*. Shuning uchun undan keyin ot kelmaydi: u allaqachon ichida, *mine phone* emas, *my phone* deymiz. Deyarli hammasi *-s* bilan yasaladi: *her → hers, our → ours, their → theirs*. *His* oxirida *-s* bor, oʻzgarmaydi. *A friend of mine* ham shu fikrga tayanadi: doʻstlarimdan biri."
      []
      {},
    # I do or I am doing
    expl "en.gram.present.simple-vs-continuous" "present-simple-continuous" "short" "en"
      "*I **drink** tea every morning. I **am drinking** tea now.* What happens again and again, or is always true: *I drink*. What is going on at this moment, or only these days: *I am drinking*. Look for the time in the situation: *every day* or *now*."
      ["I usually have tea, but today I'm having coffee.", "Water boils at 100 degrees. Look, the water is boiling!"]
      {},
    expl "en.gram.present.simple-vs-continuous" "present-simple-continuous" "short" "ru"
      "*I **drink** tea every morning. I **am drinking** tea now.* То, что повторяется или верно всегда: *I drink*. То, что идёт в эту минуту или только в эти дни: *I am drinking*. Ищите время в самой ситуации: *every day* или *now*."
      ["I usually have tea, but today I'm having coffee.", "Water boils at 100 degrees. Look, the water is boiling!"]
      { l1_contrast = "По-русски и то и другое «пью»: «я пью чай каждое утро» и «я сейчас пью чай». Подсказывает только контекст, в английском меняется сама форма глагола." },
    expl "en.gram.present.simple-vs-continuous" "present-simple-continuous" "short" "uz"
      "*I **drink** tea every morning. I **am drinking** tea now.* Takrorlanadigan yoki doim toʻgʻri narsa: *I drink*. Shu daqiqada yoki faqat shu kunlarda boʻlayotgani: *I am drinking*. Vaqtni vaziyatning oʻzidan qidiring: *every day* yoki *now*."
      ["I usually have tea, but today I'm having coffee.", "Water boils at 100 degrees. Look, the water is boiling!"]
      { l1_contrast = "Oʻzbekchada bu farq bor: *ichaman* — *I drink*, *ichyapman* — *I am drinking*. Shu juftlikka tayaning." },
    expl "en.gram.present.simple-vs-continuous" "present-simple-continuous" "why" "en"
      "Think of a timetable and a window. The present simple is a timetable: *The train **leaves** at six* is true even when the station is empty. The present continuous is a window: you look out and see *The train **is leaving***. A window shows only what goes on now and will stop. So the same verb gives two different facts. *Where do you live?* asks about your home. *Where **are you living** now?* suggests that it is not for long."
      []
      {},
    expl "en.gram.present.simple-vs-continuous" "present-simple-continuous" "why" "ru"
      "Представьте расписание и окно. Форма *leaves* — расписание: *The train **leaves** at six* верно, даже когда на вокзале пусто. Форма *is leaving* — окно: вы смотрите и видите *The train **is leaving***. В окне видно только то, что идёт сейчас и когда-нибудь закончится. Поэтому один глагол даёт два разных факта. *Where do you live?* спрашивает о доме. *Where **are you living** now?* намекает, что это ненадолго."
      []
      {},
    expl "en.gram.present.simple-vs-continuous" "present-simple-continuous" "why" "uz"
      "Jadval va derazani tasavvur qiling. *leaves* shakli — jadval: *The train **leaves** at six* vokzal boʻm-boʻsh boʻlsa ham toʻgʻri. *is leaving* shakli — deraza: qarasangiz, *The train **is leaving***. Derazada faqat hozir ketayotgan va bir kun tugaydigan narsa koʻrinadi. Shuning uchun bitta feʼl ikki xil faktni bildiradi. *Where do you live?* uy haqida soʻraydi. *Where **are you living** now?* bu uzoqqa emasligini sezdiradi."
      []
      {},
    # know, want, need: no -ing
    expl "en.gram.present.state-verbs" "state-verbs" "short" "en"
      "*I **want** some water now.* Not *I am wanting*. Some verbs don't name an action, they name a state: *know, understand, want, need, like, love, hate, believe, remember, mean, belong*. You can't see them happen, so they have no *-ing*, even when we talk about this minute."
      ["I don't understand this question. Can you help me?", "Do you want some water?"]
      {},
    expl "en.gram.present.state-verbs" "state-verbs" "short" "ru"
      "*I **want** some water now.* Форма на *-ing* здесь не нужна. Есть глаголы не о действии, а о состоянии: *know, understand, want, need, like, love, hate, believe, remember, mean, belong*. Увидеть, как это происходит, нельзя, поэтому *-ing* они не берут, даже если речь об этой минуте."
      ["I don't understand this question. Can you help me?", "Do you want some water?"]
      { l1_contrast = "По-русски «я хочу», «я знаю», «я понимаю» ничем не отличаются от «я бегу». В английском эти глаголы стоят отдельно, и слово *now* формы не меняет: *I want to go home now*." },
    expl "en.gram.present.state-verbs" "state-verbs" "short" "uz"
      "*I **want** some water now.* Bu yerda *-ing* kerak emas. Baʼzi feʼllar harakatni emas, holatni bildiradi: *know, understand, want, need, like, love, hate, believe, remember, mean, belong*. Ularning sodir boʻlishini koʻrib boʻlmaydi, shuning uchun gap shu daqiqa haqida boʻlsa ham, *-ing* olmaydi."
      ["I don't understand this question. Can you help me?", "Do you want some water?"]
      { l1_contrast = "Oʻzbekchada *xohlayapman, tushunyapman* deyish mumkin, inglizchada esa *I want, I understand*. *-yap* bor joyda har doim ham *-ing* boʻlavermaydi." },
    expl "en.gram.present.state-verbs" "state-verbs" "why" "en"
      "*-ing* shows an action with a start and an end: you can begin running and stop running. Can you stop knowing your name for five minutes? No. A state is simply on or off. So English gives it the short form: *I **know** him*. Some verbs live a double life. *I **have** a car* is a state, *I'**m having** lunch* is an action. *I **think** it's true* is my opinion, *I'**m thinking** about the exam* is work in my head. Ask yourself: is it something I do, or something that is so?"
      []
      {},
    expl "en.gram.present.state-verbs" "state-verbs" "why" "ru"
      "*-ing* показывает действие, у которого есть начало и конец: можно начать бежать и перестать. А можно ли на пять минут перестать знать своё имя? Нет. Состояние либо есть, либо нет. Поэтому английский даёт ему короткую форму: *I **know** him*. Некоторые глаголы живут двойной жизнью. *I **have** a car* — состояние, *I'**m having** lunch* — действие. *I **think** it's true* — моё мнение, *I'**m thinking** about the exam* — работа в голове. Спросите себя: я это делаю или это просто так и есть?"
      []
      {},
    expl "en.gram.present.state-verbs" "state-verbs" "why" "uz"
      "*-ing* boshi va oxiri bor harakatni koʻrsatadi: yugurishni boshlash va toʻxtatish mumkin. Ismingizni besh daqiqaga bilmay turish-chi? Yoʻq. Holat yo bor, yo yoʻq. Shuning uchun ingliz tili unga qisqa shaklni beradi: *I **know** him*. Baʼzi feʼllar ikki xil yashaydi. *I **have** a car* — holat, *I'**m having** lunch* — harakat. *I **think** it's true* — fikrim, *I'**m thinking** about the exam* — boshdagi ish. Oʻzingizdan soʻrang: buni qilyapmanmi yoki bu shunchaki shundaymi?"
      []
      {},
    # would like: a polite want
    expl "en.gram.would-like" "would-like" "short" "en"
      "*I**'d like** a tea, please. — **Would you like** sugar?* *Would like* means *want*, only softer. It is for one moment: now, today, in this café. *I **like** tea* is another thing: tea is good in general. Before a verb we add *to*: *I'd like **to pay***."
      ["I'd like a coffee, please.", "Would you like to sit here?"]
      {},
    expl "en.gram.would-like" "would-like" "short" "ru"
      "*I**'d like** a tea, please. — **Would you like** sugar?* *Would like* значит «хочу», только мягче. Это об одном случае: сейчас, сегодня, в этом кафе. *I **like** tea* — о другом: чай мне вообще нравится. Перед глаголом ставим *to*: *I'd like **to pay***."
      ["I'd like a coffee, please.", "Would you like to sit here?"]
      { l1_contrast = "«Я хотел бы» — почти точная копия: *I would like*. Только в вопросе русский чаще говорит «будете чай?» или «хотите?», а английский — *Would you like…?*" },
    expl "en.gram.would-like" "would-like" "short" "uz"
      "*I**'d like** a tea, please. — **Would you like** sugar?* *Would like* — «xohlayman», faqat muloyimroq. Bu bitta holat haqida: hozir, bugun, shu kafeda. *I **like** tea* boshqa narsa: choy menga umuman yoqadi. Feʼl oldidan *to* qoʻyamiz: *I'd like **to pay***."
      ["I'd like a coffee, please.", "Would you like to sit here?"]
      { l1_contrast = "Oʻzbekcha *istardim* yoki *mumkinmi* ga yaqin: *I would like*. Mehmonga *Choy ichasizmi?* deganda inglizcha *Would you like some tea?* boʻladi." },
    expl "en.gram.would-like" "would-like" "why" "en"
      "*Would* takes the wish one step back, and one step back sounds polite. *I want a coffee* is what a child says. *I'd like a coffee* leaves the other person some space. The question works the same way: *Do you want tea?* is fine at home, *Would you like some tea?* is for a guest. Don't mix it up with *Do you like tea?*: that asks about your taste, and nobody is going to bring you a cup. The short form is *'d*: *I'd, you'd, she'd like*. It is one for everybody, without *-s*."
      []
      {},
    expl "en.gram.would-like" "would-like" "why" "ru"
      "*Would* отодвигает желание на шаг назад, и этот шаг звучит вежливо. *I want a coffee* говорит ребёнок. *I'd like a coffee* оставляет собеседнику немного места. С вопросом так же: *Do you want tea?* годится дома, *Would you like some tea?* — для гостя. Не путайте с *Do you like tea?*: это вопрос о вкусах, и чашку вам не принесут. Краткая форма — *'d*: *I'd, you'd, she'd like*. Она одна на всех, без *-s*."
      []
      {},
    expl "en.gram.would-like" "would-like" "why" "uz"
      "*Would* istakni bir qadam orqaga suradi va shu qadam muloyim eshitiladi. *I want a coffee* deb bola aytadi. *I'd like a coffee* suhbatdoshga joy qoldiradi. Savolda ham shunday: *Do you want tea?* uyda boʻladi, *Would you like some tea?* mehmonga. *Do you like tea?* bilan adashtirmang: u didingizni soʻraydi va sizga piyola keltirishmaydi. Qisqa shakli — *'d*: *I'd, you'd, she'd like*. U hamma uchun bitta, *-s* siz."
      []
      {},
    # Who came? No did
    expl "en.gram.question.subject" "subject-questions" "short" "en"
      "*Somebody **called** you. — **Who called**?* We put *who* in the place of *somebody*, and nothing else changes: no *did*. But: *You called somebody. — Who **did you call**?* Here *who* is not the one who acts, so we need *did*."
      ["Who broke the window? — The wind.", "What happened? — I missed the bus."]
      {},
    expl "en.gram.question.subject" "subject-questions" "short" "ru"
      "*Somebody **called** you. — **Who called**?* Ставим *who* на место *somebody*, и больше ничего не меняется, *did* не нужен. Но: *You called somebody. — Who **did you call**?* Здесь *who* — не тот, кто действует, поэтому нужен *did*."
      ["Who broke the window? — The wind.", "What happened? — I missed the bus."]
      { l1_contrast = "По-русски разницу показывает падеж: «кто звонил?» и «кому ты звонил?». В английском слово одно, *who*, и разницу показывает *did*." },
    expl "en.gram.question.subject" "subject-questions" "short" "uz"
      "*Somebody **called** you. — **Who called**?* *somebody* oʻrniga *who* qoʻyamiz, boshqa hech narsa oʻzgarmaydi, *did* kerak emas. Lekin: *You called somebody. — Who **did you call**?* Bu yerda *who* harakatni bajaruvchi emas, shuning uchun *did* kerak."
      ["Who broke the window? — The wind.", "What happened? — I missed the bus."]
      { l1_contrast = "Oʻzbekchada farqni kelishik koʻrsatadi: *kim qoʻngʻiroq qildi?* va *kimga qoʻngʻiroq qilding?* Inglizchada soʻz bitta, *who*, farqni *did* koʻrsatadi." },
    expl "en.gram.question.subject" "subject-questions" "why" "en"
      "*Did* has one job in a question: to come in front of the subject. *You called* → *did you call*. In *Who called?* the subject is *who* itself, and it is already in the first place. There is nobody to step in front of, so *did* has nothing to do. A quick test: answer with one word. *Who called? — Timur.* Timur called, he acts, no *did*. *Who did you call? — Timur.* You called, Timur only picked up the phone. After *who* the verb goes as with *he*: *Who **lives** here?*, even if five people live there."
      []
      {},
    expl "en.gram.question.subject" "subject-questions" "why" "ru"
      "У *did* в вопросе одна работа: встать перед подлежащим. *You called* → *did you call*. В *Who called?* подлежащее — само *who*, и оно уже на первом месте. Вставать не перед кем, и *did* остаётся без дела. Быстрая проверка: ответьте одним словом. *Who called? — Timur.* Тимур звонил, он действует, *did* не нужен. *Who did you call? — Timur.* Звонили вы, Тимур только взял трубку. После *who* глагол как после *he*: *Who **lives** here?*, даже если живут пятеро."
      []
      {},
    expl "en.gram.question.subject" "subject-questions" "why" "uz"
      "Savolda *did* ning bitta ishi bor: egadan oldin turish. *You called* → *did you call*. *Who called?* da ega — *who* ning oʻzi va u allaqachon birinchi oʻrinda. Oldiga oʻtadigan hech kim yoʻq, shuning uchun *did* kerak emas. Tez tekshiruv: bitta soʻz bilan javob bering. *Who called? — Timur.* Timur qoʻngʻiroq qilgan, harakatni u bajargan, *did* yoʻq. *Who did you call? — Timur.* Siz qoʻngʻiroq qilgansiz, Timur faqat goʻshakni koʻtargan. *who* dan keyin feʼl *he* dan keyingidek: *Who **lives** here?*, besh kishi yashasa ham."
      []
      {},
    # look, feel, sound + adjective
    expl "en.gram.verb.linking-adjective" "linking-adjective" "short" "en"
      "*You **look tired**. The soup **smells good**.* After *look, feel, sound, smell, taste, get* we put an adjective, the same word as after *be*: *you are tired → you look tired*. No *-ly* here: it describes the person or the thing, not the action."
      ["You look tired. Did you sleep well?", "This soup smells good."]
      {},
    expl "en.gram.verb.linking-adjective" "linking-adjective" "short" "ru"
      "*You **look tired**. The soup **smells good**.* После *look, feel, sound, smell, taste, get* стоит прилагательное, то же слово, что после *be*: *you are tired → you look tired*. Окончания *-ly* здесь нет: слово описывает человека или вещь, а не действие."
      ["You look tired. Did you sleep well?", "This soup smells good."]
      { l1_contrast = "По-русски «ты выглядишь устало», «пахнет вкусно» — наречия. В английском на этом месте прилагательное: *you look tired*, *it smells good*." },
    expl "en.gram.verb.linking-adjective" "linking-adjective" "short" "uz"
      "*You **look tired**. The soup **smells good**.* *look, feel, sound, smell, taste, get* dan keyin sifat keladi, *be* dan keyingi soʻzning oʻzi: *you are tired → you look tired*. Bu yerda *-ly* yoʻq: soʻz harakatni emas, odam yoki narsani tasvirlaydi."
      ["You look tired. Did you sleep well?", "This soup smells good."]
      { l1_contrast = "Oʻzbekchada *charchagan koʻrinasan* deymiz, *koʻrinmoq* dan oldin sifat turadi. Inglizchada sifat feʼldan keyin keladi: *you look tired*." },
    expl "en.gram.verb.linking-adjective" "linking-adjective" "why" "en"
      "Put *be* in place of the verb. *You look happy* → *you are happy*: it still makes sense, so an adjective. *You sing happily* → *you are happily*: nonsense, so an adverb. These verbs work like an equals sign that says where the news came from: eyes (*look*), ears (*sound*), nose (*smell*), tongue (*taste*), skin (*feel*). *Look* can also be an action, when you turn your eyes to something. Then the adverb comes back: *She **looked** at me **angrily***."
      []
      {},
    expl "en.gram.verb.linking-adjective" "linking-adjective" "why" "ru"
      "Поставьте на место глагола *be*. *You look happy* → *you are happy*: смысл остался, значит, прилагательное. *You sing happily* → *you are happily*: бессмыслица, значит, наречие. Эти глаголы работают как знак равенства, который ещё и говорит, откуда сведения: глаза (*look*), уши (*sound*), нос (*smell*), язык (*taste*), кожа (*feel*). *Look* бывает и действием, когда вы переводите взгляд. Тогда наречие возвращается: *She **looked** at me **angrily***."
      []
      {},
    expl "en.gram.verb.linking-adjective" "linking-adjective" "why" "uz"
      "Feʼl oʻrniga *be* qoʻyib koʻring. *You look happy* → *you are happy*: maʼno saqlandi, demak, sifat. *You sing happily* → *you are happily*: maʼnosiz, demak, ravish. Bu feʼllar tenglik belgisidek ishlaydi va xabar qayerdan kelganini ham aytadi: koʻz (*look*), quloq (*sound*), burun (*smell*), til (*taste*), teri (*feel*). *Look* harakat ham boʻladi, nigohni biror narsaga qaratganda. Unda ravish qaytadi: *She **looked** at me **angrily***."
      []
      {},
    # every, all, most, both
    expl "en.gram.quantifier.every-all-most" "every-all-most" "short" "en"
      "***Every** student **has** a book. **All** students **have** books.* The idea is the same, the grammar is not. *Every* looks at them one by one, so the noun and the verb are singular. *All, most, some* look at the group: plural. *Both* is for exactly two."
      ["Every room has a window.", "Most people like music, but not all of them can sing."]
      {},
    expl "en.gram.quantifier.every-all-most" "every-all-most" "short" "ru"
      "***Every** student **has** a book. **All** students **have** books.* Мысль одна, грамматика разная. *Every* смотрит на каждого по отдельности, поэтому и существительное, и глагол в единственном числе. *All, most, some* смотрят на группу: множественное. *Both* — ровно о двух."
      ["Every room has a window.", "Most people like music, but not all of them can sing."]
      { l1_contrast = "По-русски «каждый студент» и «все студенты» устроены так же, поэтому *every student* легко запомнить. Ловушка — слово *everybody*: «все», но глагол в единственном числе: *everybody is here*." },
    expl "en.gram.quantifier.every-all-most" "every-all-most" "short" "uz"
      "***Every** student **has** a book. **All** students **have** books.* Fikr bitta, grammatika har xil. *Every* har biriga alohida qaraydi, shuning uchun ot ham, feʼl ham birlikda. *All, most, some* guruhga qaraydi: koʻplik. *Both* aynan ikkita haqida."
      ["Every room has a window.", "Most people like music, but not all of them can sing."]
      { l1_contrast = "Oʻzbekchada *har bir talaba* va *hamma talabalar*: birinchisida ot birlikda, xuddi inglizchadagidek. *hamma keldi* deymiz, inglizchada ham *everybody **is** here*." },
    expl "en.gram.quantifier.every-all-most" "every-all-most" "why" "en"
      "Imagine a teacher with a list. *Every* is the finger that goes down the list: this student, this student, this student. It touches one name at a time: *every student **is** here*. *All* is a photo of the class: *all the students **are** here*. *Of* comes in when we mean a particular group: *most **people*** are people in general, *most **of the people** in this room* are these ones. After *of* there is always *the, my, these* or a word like *them*: *most of them*, but not *most of people*."
      []
      {},
    expl "en.gram.quantifier.every-all-most" "every-all-most" "why" "ru"
      "Представьте учителя со списком. *Every* — палец, который идёт по списку: этот, этот, этот. Он касается одного имени за раз: *every student **is** here*. *All* — фотография класса: *all the students **are** here*. *Of* появляется, когда речь об определённой группе: *most **people*** — люди вообще, *most **of the people** in this room* — вот эти. После *of* всегда стоит *the, my, these* или слово вроде *them*: говорят *most of the people*, а не *most of people*."
      []
      {},
    expl "en.gram.quantifier.every-all-most" "every-all-most" "why" "uz"
      "Roʻyxat ushlagan oʻqituvchini tasavvur qiling. *Every* — roʻyxat boʻylab yuradigan barmoq: bu, bu, bu. U bir vaqtda bitta ismga tegadi: *every student **is** here*. *All* — sinfning surati: *all the students **are** here*. *Of* aniq guruh haqida gapirganda paydo boʻladi: *most **people*** — umuman odamlar, *most **of the people** in this room* — mana shular. *of* dan keyin doim *the, my, these* yoki *them* kabi soʻz turadi: *most of people* emas, *most of the people*."
      []
      {},
    # the same as, like, different from
    expl "en.gram.comparison.same-like-different" "same-like-different" "short" "en"
      "*My bag is **the same as** yours. It is **like** yours. It is **different from** yours.* Each word brings its own partner: *the same **as***, *different **from***, and *like* needs nobody. *Same* always comes with *the*. In Britain you will also hear *different to*."
      ["Your phone is the same as mine.", "My brother looks like my father."]
      {},
    expl "en.gram.comparison.same-like-different" "same-like-different" "short" "ru"
      "*My bag is **the same as** yours. It is **like** yours. It is **different from** yours.* У каждого слова свой спутник: *the same **as***, *different **from***, а *like* обходится без спутника. Перед *same* всегда стоит *the*. В Британии говорят и *different to*."
      ["Your phone is the same as mine.", "My brother looks like my father."]
      { l1_contrast = "«Такой же, как» тянет за собой *how* или *like*: *the same how you*. В английском здесь *as*: *the same as you*." },
    expl "en.gram.comparison.same-like-different" "same-like-different" "short" "uz"
      "*My bag is **the same as** yours. It is **like** yours. It is **different from** yours.* Har bir soʻzning oʻz hamrohi bor: *the same **as***, *different **from***, *like* esa hamrohsiz keladi. *same* oldidan doim *the* turadi. Britaniyada *different to* ham deyishadi."
      ["Your phone is the same as mine.", "My brother looks like my father."]
      { l1_contrast = "Oʻzbekchada *sizniki bilan bir xil*, *siznikidan boshqacha* deymiz. *bilan* bu yerda *with* emas, *as*: *the same as yours*; *-dan* esa *from*: *different from yours*." },
    expl "en.gram.comparison.same-like-different" "same-like-different" "why" "en"
      "*The same* means there is no difference: *We live in **the same** street* is one street, not two. That is why it takes *the*: there is only one. *Like* means similar: *Your street is **like** ours* is about two streets. This *like* is not the verb *like*. Check with *be*: *She **is like** her mother* (similar), *She **likes** her mother* (loves). Asking *What **is** he **like**?* we want to know what kind of person he is. Asking *What does he **like**?* we want to know what to give him."
      []
      {},
    expl "en.gram.comparison.same-like-different" "same-like-different" "why" "ru"
      "*The same* значит, что разницы нет: *We live in **the same** street* — улица одна, а не две. Потому и *the*: она единственная. *Like* значит «похож»: *Your street is **like** ours* — улиц две. Этот *like* — не глагол «нравиться». Проверяйте по *be*: *She **is like** her mother* — похожа на маму, *She **likes** her mother* — любит маму. *What **is** he **like**?* спрашивает, какой он человек. *What does he **like**?* спрашивает, что ему подарить."
      []
      {},
    expl "en.gram.comparison.same-like-different" "same-like-different" "why" "uz"
      "*The same* farq yoʻq degani: *We live in **the same** street* — koʻcha bitta, ikkita emas. *the* ham shundan: u yagona. *Like* — oʻxshash degani: *Your street is **like** ours* — koʻcha ikkita. Bu *like* «yoqtirmoq» feʼli emas. *be* bilan tekshiring: *She **is like** her mother* — onasiga oʻxshaydi, *She **likes** her mother* — onasini yaxshi koʻradi. *What **is** he **like**?* u qanaqa odamligini soʻraydi. *What does he **like**?* unga nima sovgʻa qilishni soʻraydi."
      []
      {},
    # myself, yourself
    expl "en.gram.pronoun.reflexive" "reflexive" "short" "en"
      "*He cut **him**. He cut **himself**.* In the first one there are two men. In the second there is one: he held the knife and got the cut. When the action comes back to the same person: *myself, yourself, himself, herself, ourselves, yourselves, themselves*. *By myself* means alone, without help."
      ["Careful! Don't hurt yourself.", "I live by myself."]
      {},
    expl "en.gram.pronoun.reflexive" "reflexive" "short" "ru"
      "*He cut **him**. He cut **himself**.* В первой фразе двое. Во второй один: сам держал нож и сам порезался. Когда действие возвращается к тому же человеку: *myself, yourself, himself, herself, ourselves, yourselves, themselves*. *By myself* значит «один, без помощи»."
      ["Careful! Don't hurt yourself.", "I live by myself."]
      { l1_contrast = "Русские «-ся» и «себя» обманывают: «я чувствую себя хорошо», «я моюсь», «мы встретились» — это *I feel good, I wash, we met*, без *myself*." },
    expl "en.gram.pronoun.reflexive" "reflexive" "short" "uz"
      "*He cut **him**. He cut **himself**.* Birinchi gapda ikki kishi bor. Ikkinchisida bitta: pichoqni ham oʻzi ushlagan, oʻzini ham kesib olgan. Harakat oʻsha odamning oʻziga qaytsa: *myself, yourself, himself, herself, ourselves, yourselves, themselves*. *By myself* — yolgʻiz, yordamsiz degani."
      ["Careful! Don't hurt yourself.", "I live by myself."]
      { l1_contrast = "Oʻzbekcha *oʻzimni yaxshi his qilyapman* inglizchada *I feel good*, *myself* siz. *Yuvindim, kiyindim* ham shunday: *I washed, I dressed*." },
    expl "en.gram.pronoun.reflexive" "reflexive" "why" "en"
      "The word is built from two parts, *my + self*, and *self* behaves like a noun: one *self*, two *selves*. So *yourself* is for one person and *yourselves* for several. The trap is the other way round: many everyday verbs already mean *oneself* in English and take nothing. *I **washed**, **dressed** and **felt** better* has no *myself* at all. Add it only when somebody else could be there: you can hurt, teach, see or ask another person, so you can also *hurt yourself, teach yourself, see yourself*."
      []
      {},
    expl "en.gram.pronoun.reflexive" "reflexive" "why" "ru"
      "Слово собрано из двух частей, *my + self*, а *self* ведёт себя как существительное: один *self*, два *selves*. Поэтому *yourself* — об одном, *yourselves* — о нескольких. Ловушка в другом: многие обычные глаголы по-английски уже означают «себя» и ничего не берут. В *I **washed**, **dressed** and **felt** better* нет ни одного *myself*. Добавляйте его, только если на этом месте мог быть другой человек: можно поранить, научить, увидеть, спросить кого-то, значит, можно и *hurt yourself, teach yourself, see yourself*."
      []
      {},
    expl "en.gram.pronoun.reflexive" "reflexive" "why" "uz"
      "Soʻz ikki qismdan tuzilgan: *my + self*, *self* esa otdek: bitta *self*, ikkita *selves*. Shuning uchun *yourself* bir kishi, *yourselves* bir nechta kishi haqida. Tuzoq boshqa joyda: koʻp oddiy feʼllar inglizchada «oʻzini» maʼnosini allaqachon bildiradi va hech narsa olmaydi. *I **washed**, **dressed** and **felt** better* da birorta *myself* yoʻq. Uni faqat bu oʻrinda boshqa odam ham boʻlishi mumkin boʻlsa qoʻshing: boshqani jarohatlash, oʻrgatish, koʻrish, soʻrash mumkin, demak, *hurt yourself, teach yourself, see yourself* ham boʻladi."
      []
      {},
    # still and not … any more
    expl "en.gram.adverb.still-any-more" "still-any-more" "short" "en"
      "*He **still** lives here. He does**n't** live here **any more**.* *Still*: it began before and goes on. *Not … any more*: it went on and has stopped. *Still* stands where *always* stands, before the verb but after *am, is, are*. *Any more* goes to the end."
      ["It's ten o'clock, and Timur is still in bed.", "My aunt doesn't work here any more."]
      {},
    expl "en.gram.adverb.still-any-more" "still-any-more" "short" "ru"
      "*He **still** lives here. He does**n't** live here **any more**.* *Still*: началось раньше и продолжается. *Not … any more*: продолжалось и закончилось. *Still* стоит там же, где *always*: перед глаголом, но после *am, is, are*. *Any more* уходит в конец."
      ["It's ten o'clock, and Timur is still in bed.", "My aunt doesn't work here any more."]
      { l1_contrast = "«Ещё» и «уже не» по-русски стоят перед глаголом: «ещё живёт», «уже не живёт». В английском *still* тоже перед глаголом, а *any more* — в самом конце." },
    expl "en.gram.adverb.still-any-more" "still-any-more" "short" "uz"
      "*He **still** lives here. He does**n't** live here **any more**.* *Still*: oldin boshlangan va davom etyapti. *Not … any more*: davom etgan va tugagan. *Still* *always* turgan joyda turadi: feʼldan oldin, lekin *am, is, are* dan keyin. *Any more* oxiriga oʻtadi."
      ["It's ten o'clock, and Timur is still in bed.", "My aunt doesn't work here any more."]
      { l1_contrast = "*Hali ham* va *endi … emas* feʼldan oldin keladi. Inglizchada *still* feʼldan oldin, *any more* esa gapning eng oxirida: *He doesn't live here any more*." },
    expl "en.gram.adverb.still-any-more" "still-any-more" "why" "en"
      "Both words compare now with before. *Still* says that the picture hasn't changed, and often that this is a surprise: *It's June, and it's **still** cold*. *Any more* says that it has changed: *It isn't cold **any more***. The negative is already in *not*, so there is one *no* in the sentence, not two. *I still don't know* is another useful pair: the not-knowing goes on. Here *still* comes before *don't*. Compare: *I **don't** live there **any more*** (I left), *I **still don't** live there* (I'm waiting to move in)."
      []
      {},
    expl "en.gram.adverb.still-any-more" "still-any-more" "why" "ru"
      "Оба слова сравнивают «сейчас» с «раньше». *Still* говорит, что картина не изменилась, и часто с удивлением: *It's June, and it's **still** cold*. *Any more* говорит, что изменилась: *It isn't cold **any more***. Отрицание уже сидит в *not*, поэтому «нет» во фразе одно. Полезная пара — *I still don't know*: незнание продолжается. Здесь *still* стоит перед *don't*. Сравните: *I **don't** live there **any more*** — я уехал, *I **still don't** live there* — всё ещё жду переезда."
      []
      {},
    expl "en.gram.adverb.still-any-more" "still-any-more" "why" "uz"
      "Ikkala soʻz ham «hozir» ni «oldin» bilan solishtiradi. *Still* manzara oʻzgarmaganini aytadi, koʻpincha hayrat bilan: *It's June, and it's **still** cold*. *Any more* oʻzgarganini aytadi: *It isn't cold **any more***. Inkor allaqachon *not* da bor, shuning uchun gapda inkor bitta. Foydali juftlik — *I still don't know*: bilmaslik davom etyapti. Bu yerda *still* *don't* dan oldin turadi. Solishtiring: *I **don't** live there **any more*** — koʻchib ketganman, *I **still don't** live there* — koʻchishni kutyapman."
      []
      {},
  ],
} | s.File
