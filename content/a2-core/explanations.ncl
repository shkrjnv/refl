# CEFR A2 core, batch 1: explanations of the past (docs/02, «Объяснение»).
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
    # was / were
    expl "en.gram.be.past" "be-past" "short" "en"
      "*I **was** at home. You **were** at work.* The past of *am* and *is* is *was*, the past of *are* is *were*. *Not* sticks to the end: *wasn't, weren't*. For a question the two words swap places: *Were you at home?*"
      ["I was at home, and my friends were at the cinema without me.", "Were you cold last night? No, I wasn't."]
      {},
    expl "en.gram.be.past" "be-past" "short" "ru"
      "*I **was** at home. You **were** at work.* У *am* и *is* прошедшее *was*, у *are* — *were*. *Not* приклеивается в конец: *wasn't, weren't*. В вопросе слова меняются местами: *Were you at home?*"
      ["I was at home, and my friends were at the cinema without me.", "Were you cold last night? No, I wasn't."]
      { l1_contrast = "По-русски «был» меняется по роду: был, была, было. Английскому род не важен, важно, кто это: *he was*, *she was*, но *they were*." },
    expl "en.gram.be.past" "be-past" "short" "uz"
      "*I **was** at home. You **were** at work.* *am* va *is* ning oʻtgan zamoni *was*, *are* niki *were*. *Not* oxiriga yopishadi: *wasn't, weren't*. Savolda ikki soʻz oʻrin almashadi: *Were you at home?*"
      ["I was at home, and my friends were at the cinema without me.", "Were you cold last night? No, I wasn't."]
      { l1_contrast = "Oʻzbekchada *edi* gap oxirida turadi va shaxs qoʻshimchasini oladi: *uyda edim, uyda edik*. Inglizchada *was / were* egadan keyin keladi: *I was at home, we were at home*." },
    expl "en.gram.be.past" "be-past" "why" "en"
      "*Be* is the only English verb with two past forms, because it already had three in the present. The pairs keep their partners: *am, is → was*; *are → were*. So *you* always takes *were*, even when you talk to one person. *Be* also does its own work: it makes questions and negatives without a helper. That is why there is no *did* here: *Were you tired?*, *I wasn't tired*."
      []
      {},
    expl "en.gram.be.past" "be-past" "why" "ru"
      "*Be* — единственный английский глагол с двумя формами прошедшего: в настоящем у него их и так три. Пары не распадаются: *am, is → was*; *are → were*. Поэтому с *you* всегда *were*, даже если перед вами один человек. И ещё *be* справляется сам: вопросы и отрицания строит без помощника. Поэтому *did* здесь не нужен: *Were you tired?*, *I wasn't tired*."
      []
      {},
    expl "en.gram.be.past" "be-past" "why" "uz"
      "*Be* oʻtgan zamonda ikki shaklga ega yagona inglizcha feʼl: hozirgi zamonda uning shakli uchta edi. Juftliklar buzilmaydi: *am, is → was*; *are → were*. Shuning uchun *you* bilan doim *were* keladi, qarshingizda bir kishi boʻlsa ham. Yana *be* savol va inkorni yordamchisiz oʻzi yasaydi. Demak, bu yerda *did* kerak emas: *Were you tired?*, *I wasn't tired*."
      []
      {},
    # Past simple: -ed
    expl "en.gram.past-simple.regular" "past-regular" "short" "en"
      "*We play**ed** football yesterday.* The action is over, so the verb gets *-ed*. One form for everybody: *I played, she played, they played*. Watch the spelling: *live → lived*, *stop → sto**pp**ed*, *study → stud**ied***."
      ["We watched the match and shouted at the TV.", "It rained all weekend, so I finished my book."]
      {},
    expl "en.gram.past-simple.regular" "past-regular" "short" "ru"
      "*We play**ed** football yesterday.* Действие закончилось, и глагол получает *-ed*. Форма одна на всех: *I played, she played, they played*. Следите за написанием: *live → lived*, *stop → sto**pp**ed*, *study → stud**ied***."
      ["We watched the match and shouted at the TV.", "It rained all weekend, so I finished my book."]
      { l1_contrast = "По-русски прошедшее меняется по роду и числу: играл, играла, играли. В английском всё это одно слово: *played*. Зато *I played* может значить и «играл», и «сыграл»." },
    expl "en.gram.past-simple.regular" "past-regular" "short" "uz"
      "*We play**ed** football yesterday.* Harakat tugagan, shuning uchun feʼlga *-ed* qoʻshiladi. Shakl hamma uchun bitta: *I played, she played, they played*. Yozilishiga eʼtibor bering: *live → lived*, *stop → sto**pp**ed*, *study → stud**ied***."
      ["We watched the match and shouted at the TV.", "It rained all weekend, so I finished my book."]
      { l1_contrast = "Oʻzbekchada shaxs feʼl oxirida koʻrinadi: *oʻynadim, oʻynadi, oʻynadik*. Inglizchada *played* oʻzgarmaydi, shuning uchun egani tushirib boʻlmaydi: *I played, he played, we played*." },
    expl "en.gram.past-simple.regular" "past-regular" "why" "en"
      "*-ed* is a stamp on the verb: this is finished. The verb carries the stamp by itself, so *was* has no job here: *I worked*, not *I was worked*. The spelling protects the sound. In *stop* the *o* is short; with one *p*, *stoped* would be read like *hoped*. So the *p* doubles. *Study* changes *y* to *i* because a consonant comes before it; in *play* a vowel comes before it, and *y* stays: *played*."
      []
      {},
    expl "en.gram.past-simple.regular" "past-regular" "why" "ru"
      "*-ed* — это печать на глаголе: сделано. Печать глагол носит сам, поэтому *was* здесь лишний: *I worked*, а не *I was worked*. Написание бережёт звук. В *stop* гласная короткая; с одной *p* слово *stoped* читалось бы как *hoped*. Поэтому *p* удваивается. В *study* перед *y* согласная, и *y* меняется на *i*: *studied*. В *play* перед *y* гласная, и *y* остаётся: *played*."
      []
      {},
    expl "en.gram.past-simple.regular" "past-regular" "why" "uz"
      "*-ed* feʼlga bosilgan muhr: ish tugagan. Muhrni feʼlning oʻzi koʻtarib yuradi, shuning uchun *was* bu yerda ortiqcha: *I worked*, *I was worked* emas. Yozuv tovushni saqlaydi. *stop* da unli qisqa; bitta *p* bilan *stoped* soʻzi *hoped* kabi oʻqilardi. Shuning uchun *p* ikkita boʻladi. *study* da *y* dan oldin undosh bor, *y* oʻrniga *i* keladi: *studied*. *play* da esa oldida unli turibdi va *y* qoladi: *played*."
      []
      {},
    # Past simple: irregular verbs
    expl "en.gram.past-simple.irregular" "past-irregular" "short" "en"
      "*We **went** to Khiva. I **bought** a hat.* About two hundred verbs don't take *-ed*: they have a form of their own, *go → went*, *buy → bought*. You learn it together with the verb. It is the same for everybody: *I went, she went, they went*."
      ["I went to bed early and slept badly.", "She bought one apple and paid with a hundred-dollar note."]
      {},
    expl "en.gram.past-simple.irregular" "past-irregular" "short" "ru"
      "*We **went** to Khiva. I **bought** a hat.* Около двухсот глаголов не берут *-ed*: у них своя форма, *go → went*, *buy → bought*. Её учат вместе с глаголом. Она одна на всех: *I went, she went, they went*."
      ["I went to bed early and slept badly.", "She bought one apple and paid with a hundred-dollar note."]
      { l1_contrast = "В русском тоже есть такое: «иду», но «шёл». Мы не замечаем этого, потому что выучили форму в детстве. С *go → went* происходит то же самое." },
    expl "en.gram.past-simple.irregular" "past-irregular" "short" "uz"
      "*We **went** to Khiva. I **bought** a hat.* Ikki yuzga yaqin feʼl *-ed* olmaydi: ularning oʻz shakli bor, *go → went*, *buy → bought*. Uni feʼl bilan birga yodlaymiz. Shakl hamma uchun bitta: *I went, she went, they went*."
      ["I went to bed early and slept badly.", "She bought one apple and paid with a hundred-dollar note."]
      { l1_contrast = "Oʻzbekchada feʼl oʻzagi deyarli oʻzgarmaydi: *bor — bordim, ol — oldim*. Inglizchada bunday feʼllarning oʻtgan zamoni alohida soʻzdek yodlanadi: *go — went, take — took*." },
    expl "en.gram.past-simple.irregular" "past-irregular" "why" "en"
      "These are the oldest and busiest verbs in English. People said them so often that nobody rounded them down to *-ed*. There is some order inside. Many change only the vowel: *drink → drank*, *begin → began*, *write → wrote*. Some end in *-ought* or *-aught*: *buy → bought*, *bring → brought*, *teach → taught*. Short ones in *-t* often don't change at all: *put, cut, cost*. Learn them in these small groups, not from A to Z."
      []
      {},
    expl "en.gram.past-simple.irregular" "past-irregular" "why" "ru"
      "Это самые старые и самые ходовые глаголы английского. Их говорили так часто, что под общее правило с *-ed* они не попали. Внутри есть порядок. Многие меняют только гласную: *drink → drank*, *begin → began*, *write → wrote*. Часть оканчивается на *-ought* и *-aught*: *buy → bought*, *bring → brought*, *teach → taught*. Короткие на *-t* часто не меняются вовсе: *put, cut, cost*. Учите такими группами, а не по алфавиту."
      []
      {},
    expl "en.gram.past-simple.irregular" "past-irregular" "why" "uz"
      "Bular ingliz tilining eng qadimgi va eng koʻp ishlatiladigan feʼllari. Ularni shunchalik tez-tez aytishganki, *-ed* qoidasiga tushmay qolgan. Ichida tartib bor. Koʻpida faqat unli oʻzgaradi: *drink → drank*, *begin → began*, *write → wrote*. Bir qismi *-ought* yoki *-aught* bilan tugaydi: *buy → bought*, *bring → brought*, *teach → taught*. *-t* bilan tugagan qisqa feʼllar koʻpincha oʻzgarmaydi: *put, cut, cost*. Alifbo boʻyicha emas, shunday guruhlar bilan yodlang."
      []
      {},
    # Past simple: did and didn't
    expl "en.gram.past-simple.did" "past-did" "short" "en"
      "*You **went** home. **Did** you **go** home?* In a question *did* comes first and takes the past with it, so the verb goes back to its first form. The same with *didn't*: *I **didn't go***. *Did* is one for everybody: *did I, did she, did they*."
      ["Did you call me? No, I didn't. My phone did it by itself.", "We didn't go anywhere, and it was wonderful."]
      {},
    expl "en.gram.past-simple.did" "past-did" "short" "ru"
      "*You **went** home. **Did** you **go** home?* В вопросе вперёд выходит *did* и забирает прошедшее себе, а глагол возвращается в первую форму. С *didn't* так же: *I **didn't go***. *Did* один на всех: *did I, did she, did they*."
      ["Did you call me? No, I didn't. My phone did it by itself.", "We didn't go anywhere, and it was wonderful."]
      { l1_contrast = "По-русски вопрос делает интонация: «Ты видел фильм?» В английском этого мало, нужен *did*: *Did you see the film?* И прошедшее в русском глаголе остаётся («не видел»), а в английском уходит в *didn't*: *didn't see*." },
    expl "en.gram.past-simple.did" "past-did" "short" "uz"
      "*You **went** home. **Did** you **go** home?* Savolda oldinga *did* chiqadi va oʻtgan zamonni oʻziga oladi, feʼl esa birinchi shakliga qaytadi. *Didn't* bilan ham shunday: *I **didn't go***. *Did* hamma uchun bitta: *did I, did she, did they*."
      ["Did you call me? No, I didn't. My phone did it by itself.", "We didn't go anywhere, and it was wonderful."]
      { l1_contrast = "Oʻzbekchada savolni *-mi*, inkorni *-ma* yasaydi, oʻtgan zamon esa feʼlda qoladi: *koʻrdingmi, koʻrmadim*. Inglizchada bu ishni alohida soʻz qiladi, *did* yoki *didn't*, va feʼl oddiy shaklda qoladi: *Did you see? I didn't see*." },
    expl "en.gram.past-simple.did" "past-did" "why" "en"
      "You know this from the present: in *Does she **work**?* the *-s* jumps from the verb to *does*. The past does the same. The sentence has one past mark, and the first verb wears it. In *She worked* that is *worked*. In *Did she work?* it is *did*. So say *Did she work?*, not *Did she worked?*: that one wears two marks for one past. Compare: *He didn't **see** me* is right, and so is *He **saw** me*: one mark each time."
      []
      {},
    expl "en.gram.past-simple.did" "past-did" "why" "ru"
      "Вы это уже видели в настоящем: в *Does she **work**?* окончание *-s* перепрыгнуло с глагола на *does*. В прошедшем то же самое. Отметка прошедшего в предложении одна, и носит её первый глагол. В *She worked* это *worked*. В *Did she work?* это *did*. Поэтому *Did she work?*, а не *Did she worked?*: там две отметки на одно прошедшее. Сравните: *He didn't **see** me* и *He **saw** me*, отметка каждый раз одна."
      []
      {},
    expl "en.gram.past-simple.did" "past-did" "why" "uz"
      "Buni hozirgi zamonda koʻrgansiz: *Does she **work**?* da *-s* feʼldan *does* ga sakrab oʻtgan. Oʻtgan zamonda ham shunday. Gapda oʻtgan zamon belgisi bitta va uni birinchi feʼl koʻtaradi. *She worked* da bu *worked*. *Did she work?* da bu *did*. Shuning uchun *Did she worked?* emas, *Did she work?* deymiz: birinchisida bitta oʻtgan zamonga ikkita belgi qoʻyilgan. Solishtiring: *He didn't **see** me* va *He **saw** me*, har safar belgi bitta."
      []
      {},
    # Past continuous: was doing
    expl "en.gram.past-continuous.form" "past-continuous" "short" "en"
      "*At nine I **was doing** my homework.* At nine the homework was open on the desk: started, not finished. Take *was* or *were* and add *-ing* to the verb. Question and negative go through *be*: *Were you sleeping? I wasn't sleeping.*"
      ["At midnight we were still arguing about the pizza.", "I wasn't sleeping. I was thinking with my eyes closed."]
      {},
    expl "en.gram.past-continuous.form" "past-continuous" "short" "ru"
      "*At nine I **was doing** my homework.* В девять тетрадь лежала открытой: начал, но не закончил. Берём *was* или *were*, а к глаголу добавляем *-ing*. Вопрос и отрицание строит *be*: *Were you sleeping? I wasn't sleeping.*"
      ["At midnight we were still arguing about the pizza.", "I wasn't sleeping. I was thinking with my eyes closed."]
      { l1_contrast = "«Я писал письмо» по-русски — и процесс, и просто факт. В английском придётся выбрать: *I was writing* (был в процессе) или *I wrote* (сделал, и дело закрыто)." },
    expl "en.gram.past-continuous.form" "past-continuous" "short" "uz"
      "*At nine I **was doing** my homework.* Soat toʻqqizda daftar ochiq edi: boshlangan, lekin tugamagan. *was* yoki *were* ni olamiz, feʼlga *-ing* qoʻshamiz. Savol va inkorni *be* yasaydi: *Were you sleeping? I wasn't sleeping.*"
      ["At midnight we were still arguing about the pizza.", "I wasn't sleeping. I was thinking with my eyes closed."]
      { l1_contrast = "Bu shakl oʻzbekcha *yozayotgan edim* ga yaqin: *I was writing*. *Yozdim* esa *I wrote*. Farqi shuki, inglizchada *was* tushib qolmaydi va egadan keyin turadi." },
    expl "en.gram.past-continuous.form" "past-continuous" "why" "en"
      "Think of a photo and a finished list. *I **was writing** a letter at nine* is the photo: the pen is moving, and we don't know if the letter got finished. *I **wrote** a letter* is the list: letter, done. The form is one you know. *I **am** writing* is the photo of now; move *am* into the past and you get *I **was** writing*. That is why both parts are needed: *was* says when, *-ing* says that it was going on."
      []
      {},
    expl "en.gram.past-continuous.form" "past-continuous" "why" "ru"
      "Представьте фотографию и список сделанного. *I **was writing** a letter at nine* — фотография: ручка движется, и неизвестно, дописано ли письмо. *I **wrote** a letter* — список: письмо, готово. Форма вам знакома. *I **am** writing* — снимок этой минуты; сдвиньте *am* в прошлое и получите *I **was** writing*. Поэтому нужны обе части: *was* говорит когда, *-ing* — что действие шло."
      []
      {},
    expl "en.gram.past-continuous.form" "past-continuous" "why" "uz"
      "Surat bilan bajarilgan ishlar roʻyxatini tasavvur qiling. *I **was writing** a letter at nine* — surat: ruchka yurib turibdi, xat tugagan-tugamagani nomaʼlum. *I **wrote** a letter* — roʻyxat: xat, tayyor. Shakl sizga tanish. *I **am** writing* — shu daqiqaning surati; *am* ni oʻtgan zamonga oʻtkazsangiz, *I **was** writing* chiqadi. Shuning uchun ikkala qism ham kerak: *was* qachonligini, *-ing* esa ish davom etayotganini bildiradi."
      []
      {},
    # was doing when it happened
    expl "en.gram.past-continuous.when-while" "past-when-while" "short" "en"
      "*I **was walking** home when it **started** to rain.* Two past actions, two jobs. The long one is the background: *was walking*. The short one happens in the middle of it: *started*. *While* usually opens the long one, *when* the short one."
      ["I was having a shower when the water stopped.", "While we were looking for the map, the train left."]
      {},
    expl "en.gram.past-continuous.when-while" "past-when-while" "short" "ru"
      "*I **was walking** home when it **started** to rain.* Два прошедших действия, две роли. Длинное — фон: *was walking*. Короткое случается посреди него: *started*. *While* обычно открывает длинное, *when* — короткое."
      ["I was having a shower when the water stopped.", "While we were looking for the map, the train left."]
      { l1_contrast = "Подсказка из русского: «шёл, когда начался дождь». Глагол несовершенного вида (шёл, спал, читал) здесь обычно даёт *was -ing*, совершенного (начался, позвонил, упал) — *started, called, fell*." },
    expl "en.gram.past-continuous.when-while" "past-when-while" "short" "uz"
      "*I **was walking** home when it **started** to rain.* Ikki oʻtgan harakat, ikki vazifa. Uzuni — fon: *was walking*. Qisqasi uning oʻrtasida sodir boʻladi: *started*. *While* odatda uzun harakatni, *when* esa qisqasini boshlaydi."
      ["I was having a shower when the water stopped.", "While we were looking for the map, the train left."]
      { l1_contrast = "Oʻzbekcha *ketayotgan edim, yomgʻir boshlandi* gapidagi farq xuddi shunday: *-yotgan edim* → *was walking*, *-di* → *started*. *-yotganda* esa koʻpincha *while* boʻladi: *kutayotganimda* → *while I was waiting*." },
    expl "en.gram.past-continuous.when-while" "past-when-while" "why" "en"
      "Compare two concerts. *When the singer came out, people **were shouting***: they had been shouting for ten minutes, and he walked into the noise. *When the singer came out, people **shouted***: it was quiet, they saw him, and then the noise began. The words are almost the same, the order of events is not. *Was / were + -ing* says the action was already going on. The past simple says that it happened next. So when several things happen one after another, all of them are past simple: *He came in, sat down and opened a book.*"
      []
      {},
    expl "en.gram.past-continuous.when-while" "past-when-while" "why" "ru"
      "Сравните два концерта. *When the singer came out, people **were shouting***: кричали уже минут десять, и певец вышел в этот шум. *When the singer came out, people **shouted***: было тихо, его увидели и закричали. Слова почти те же, а порядок событий другой. *Was / were + -ing* говорит, что действие уже шло. Простое прошедшее говорит, что оно случилось следом. Поэтому события одно за другим все стоят в простом прошедшем: *He came in, sat down and opened a book.*"
      []
      {},
    expl "en.gram.past-continuous.when-while" "past-when-while" "why" "uz"
      "Ikki konsertni solishtiring. *When the singer came out, people **were shouting***: odamlar oʻn daqiqadan beri qichqirayotgan edi, xonanda shovqin ichiga chiqdi. *When the singer came out, people **shouted***: jimjit edi, uni koʻrib qichqirib yuborishdi. Soʻzlar deyarli bir xil, voqealar tartibi esa boshqa. *Was / were + -ing* ish allaqachon davom etayotganini bildiradi. Oddiy oʻtgan zamon ish keyin sodir boʻlganini bildiradi. Shuning uchun ketma-ket voqealarning hammasi oddiy oʻtgan zamonda turadi: *He came in, sat down and opened a book.*"
      []
      {},
    # used to: before, but not now
    expl "en.gram.used-to" "used-to" "short" "en"
      "*My father **used to smoke**.* He smoked for a long time, and now he doesn't. *Used to* + the first form of the verb is for past habits and states that are over. After *did* we write it without *-d*: *Did he **use to** smoke? He didn't **use to** smoke.* Some books keep the *-d* here, so both spellings are accepted."
      ["I used to be afraid of the dark. Now I'm afraid of the electricity bill.", "Did you use to live here?"]
      {},
    expl "en.gram.used-to" "used-to" "short" "ru"
      "*My father **used to smoke**.* Он долго курил, а теперь не курит. *Used to* + первая форма глагола — о привычках и состояниях, которые остались в прошлом. После *did* пишем без *-d*: *Did he **use to** smoke? He didn't **use to** smoke.* В некоторых книгах *-d* здесь оставляют, поэтому принимаются оба написания."
      ["I used to be afraid of the dark. Now I'm afraid of the electricity bill.", "Did you use to live here?"]
      { l1_contrast = "По-русски это «раньше» + глагол: «раньше я жил в Бухаре». Отдельного слова *before* не нужно, *used to* уже говорит «раньше»." },
    expl "en.gram.used-to" "used-to" "short" "uz"
      "*My father **used to smoke**.* U uzoq vaqt chekkan, endi chekmaydi. *Used to* + feʼlning birinchi shakli ilgari boʻlgan, endi yoʻq odat va holatlar uchun. *Did* dan keyin *-d* siz yozamiz: *Did he **use to** smoke? He didn't **use to** smoke.* Baʼzi kitoblarda bu yerda *-d* saqlanadi, shuning uchun ikkala yozuv ham qabul qilinadi."
      ["I used to be afraid of the dark. Now I'm afraid of the electricity bill.", "Did you use to live here?"]
      { l1_contrast = "Oʻzbekcha *-ar edim* ga juda yaqin: *yashar edim* → *I used to live*. *Oldin* soʻzini qoʻshish shart emas, bu maʼno *used to* ning ichida bor." },
    expl "en.gram.used-to" "used-to" "why" "en"
      "*I **lived** in Bukhara* only tells you a fact. *I **used to live** in Bukhara* adds: and now I don't. That second half is the reason to choose it. It needs time to be a habit, so one event doesn't fit: *Last Friday I **went** to the dentist*, not *used to go*. And it only looks into the past. For today's habit say *I usually walk*. One look-alike: *I **am used to** noise* means that noise doesn't bother me, and it is a different phrase."
      []
      {},
    expl "en.gram.used-to" "used-to" "why" "ru"
      "*I **lived** in Bukhara* просто сообщает факт. *I **used to live** in Bukhara* добавляет: а теперь нет. Ради этой второй половины его и выбирают. Привычке нужно время, поэтому одно событие сюда не подходит: *Last Friday I **went** to the dentist*, а не *used to go*. И смотрит оно только в прошлое: о сегодняшней привычке говорят *I usually walk*. Есть двойник: *I **am used to** noise* значит «я привык к шуму», это другое выражение."
      []
      {},
    expl "en.gram.used-to" "used-to" "why" "uz"
      "*I **lived** in Bukhara* shunchaki faktni aytadi. *I **used to live** in Bukhara* esa qoʻshib qoʻyadi: endi yashamayman. Uni aynan shu ikkinchi yarmi uchun tanlashadi. Odatga vaqt kerak, shuning uchun bitta voqea toʻgʻri kelmaydi: *Last Friday I **went** to the dentist*, *used to go* emas. U faqat oʻtmishga qaraydi: bugungi odat haqida *I usually walk* deyiladi. Oʻxshash ibora bor: *I **am used to** noise* «shovqinga oʻrganib qolganman» degani, bu boshqa ibora."
      []
      {},
  ],
} | s.File
