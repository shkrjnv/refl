# CEFR A2 core, batch 5: explanations (docs/02, «Объяснение»).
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
    # could: умел и мог раньше
    expl
      "en.gram.modal.could-ability"
      "could-ability"
      "short"
      "en"
      "*Now I **can** ride a horse. When I was six, I **couldn't**.* *Could* is *can* in the past. The verb after it is in its first form: *I could **read** when I was four.* The question starts with *could*: *Could you swim at that age?*"
      ["My grandfather could swim across the river when he was young.", "I couldn't sleep last night."]
      {},
    expl
      "en.gram.modal.could-ability"
      "could-ability"
      "short"
      "ru"
      "*Now I **can** ride a horse. When I was six, I **couldn't**.* *Could* — это *can* в прошлом. Глагол после него в первой форме: *I could **read** when I was four.* Вопрос начинается с *could*: *Could you swim at that age?*"
      ["My grandfather could swim across the river when he was young.", "I couldn't sleep last night."]
      { l1_contrast = "«Мог», «умел», «смог» — в английском это не одно слово. «Умел, мог вообще» — *could*. «Смог в тот раз» — *managed to* или *was able to*." },
    expl
      "en.gram.modal.could-ability"
      "could-ability"
      "short"
      "uz"
      "*Now I **can** ride a horse. When I was six, I **couldn't**.* *Could* — oʻtgan zamondagi *can*. Undan keyin feʼl birinchi shaklda: *I could **read** when I was four.* Savol *could* bilan boshlanadi: *Could you swim at that age?*"
      ["My grandfather could swim across the river when he was young.", "I couldn't sleep last night."]
      { l1_contrast = "*Suza olardim* — *I could swim*. Oʻzbekchadagi *-a olmoq* oʻtgan zamonda ham bitta, inglizchada esa oʻsha safar uddalagan boʻlsangiz, *managed to* kerak." },
    expl
      "en.gram.modal.could-ability"
      "could-ability"
      "why"
      "en"
      "*Could* already carries the past, so the verb doesn't need to show it again: *could read*, not *could readed*. *Could* tells what somebody was able to do at any time in those years: *He could run fast.* About one success on one day English says something else: *The door was locked, but we **managed to** get in*, or *we **were able to** get in*. A failure is different: *couldn't* is right for one day as well: *I **couldn't** find my keys this morning.*"
      []
      {},
    expl
      "en.gram.modal.could-ability"
      "could-ability"
      "why"
      "ru"
      "Прошлое уже сидит в *could*, поэтому глаголу незачем показывать его ещё раз: *could read*, а не *could readed*. *Could* говорит, что человек мог это в те годы в любой день: *He could run fast.* Про удачу в один конкретный день скажут иначе: *The door was locked, but we **managed to** get in* или *we **were able to** get in*. С неудачей проще: *couldn't* годится и для одного дня: *I **couldn't** find my keys this morning.*"
      []
      {},
    expl
      "en.gram.modal.could-ability"
      "could-ability"
      "why"
      "uz"
      "Oʻtgan zamon *could* ning oʻzida bor, shuning uchun feʼl uni yana koʻrsatmaydi: *could readed* emas, *could read*. *Could* odam oʻsha yillarda buni istalgan kuni qila olganini aytadi: *He could run fast.* Bir kungi bitta muvaffaqiyat haqida boshqacha aytiladi: *The door was locked, but we **managed to** get in* yoki *we **were able to** get in*. Uddalay olmaslik osonroq: *couldn't* bir kun haqida ham toʻgʻri: *I **couldn't** find my keys this morning.*"
      []
      {},
    # should: совет
    expl
      "en.gram.modal.should"
      "should"
      "short"
      "en"
      "*You've got a temperature. You **should stay** at home. You **shouldn't go** to school.* *Should* gives advice: this is a good idea. *Shouldn't*: this is a bad idea. After it comes the first form, without *to* and without *-s*: *She should **eat** more.*"
      ["Your shoes are wet. You should take them off.", "He shouldn't drive so fast."]
      {},
    expl
      "en.gram.modal.should"
      "should"
      "short"
      "ru"
      "*You've got a temperature. You **should stay** at home. You **shouldn't go** to school.* *Should* даёт совет: так будет лучше. *Shouldn't* — так делать не стоит. Дальше идёт первая форма, без *to* и без *-s*: *She should **eat** more.*"
      ["Your shoes are wet. You should take them off.", "He shouldn't drive so fast."]
      { l1_contrast = "«Тебе следует пойти», «тебе стоит пойти»: по-русски человек в дательном падеже. В английском он подлежащее: ***You** should go*, а не *to you*." },
    expl
      "en.gram.modal.should"
      "should"
      "short"
      "uz"
      "*You've got a temperature. You **should stay** at home. You **shouldn't go** to school.* *Should* maslahat beradi: shunday qilgan yaxshi. *Shouldn't* — bunday qilmagan maʼqul. Undan keyin birinchi shakl, *to* va *-s* siz: *She should **eat** more.*"
      ["Your shoes are wet. You should take them off.", "He shouldn't drive so fast."]
      { l1_contrast = "*Borsang yaxshi boʻlardi*, *borishing kerak* — inglizchada bitta soʻz: *You **should** go*. *Kerak* ning oʻrnida oxirda emas, feʼldan oldin turadi." },
    expl
      "en.gram.modal.should"
      "should"
      "why"
      "en"
      "*Should* leaves the choice to the other person. *You **should** see a doctor* is what a friend says; the friend can't make you go. *You **have to** see a doctor* means there is no choice. So *should* also sounds softer with *I think*: *I think you should call her.* When we don't agree, *not* moves to the front: *I **don't think** you should call her.* *Ought to* means the same, but people use it less, and it does take *to*: *You ought **to** call her.*"
      []
      {},
    expl
      "en.gram.modal.should"
      "should"
      "why"
      "ru"
      "*Should* оставляет выбор за собеседником. *You **should** see a doctor* скажет друг: он советует, но не заставит. *You **have to** see a doctor* значит, что выбора нет. Поэтому *should* часто смягчают через *I think*: *I think you should call her.* А если мы против, *not* переходит вперёд: *I **don't think** you should call her.* *Ought to* значит то же самое, но встречается реже, и вот ему *to* нужно: *You ought **to** call her.*"
      []
      {},
    expl
      "en.gram.modal.should"
      "should"
      "why"
      "uz"
      "*Should* tanlovni suhbatdoshga qoldiradi. *You **should** see a doctor* — buni doʻst aytadi: maslahat beradi, majburlamaydi. *You **have to** see a doctor* esa boshqa yoʻl yoʻqligini bildiradi. Shuning uchun *should* koʻpincha *I think* bilan yumshatiladi: *I think you should call her.* Qarshi boʻlsak, *not* oldinga oʻtadi: *I **don't think** you should call her.* *Ought to* ham shu maʼnoda, lekin kamroq ishlatiladi va unga *to* kerak: *You ought **to** call her.*"
      []
      {},
    # have to и must: обязан
    expl
      "en.gram.modal.have-to"
      "have-to"
      "short"
      "en"
      "*My sister is a nurse. She **has to** work at night.* It isn't her choice, it's her job. *Have to* changes like *have*: *I have to, she has to*. In the past: *had to*. The question needs *do*: ***Do** you **have to** go?* *Must* means nearly the same, but takes no *to*: *I **must go**.*"
      ["I have to get up at six tomorrow.", "We had to wait for an hour."]
      {},
    expl
      "en.gram.modal.have-to"
      "have-to"
      "short"
      "ru"
      "*My sister is a nurse. She **has to** work at night.* Это не её выбор, такая работа. *Have to* меняется как *have*: *I have to, she has to*. В прошлом — *had to*. Вопрос строится с *do*: ***Do** you **have to** go?* *Must* значит почти то же, но без *to*: *I **must go**.*"
      ["I have to get up at six tomorrow.", "We had to wait for an hour."]
      { l1_contrast = "«Мне надо идти», «мне пришлось ждать»: по-русски «мне», в английском ***I** have to go, **I** had to wait*. «Пришлось» — это *had to*." },
    expl
      "en.gram.modal.have-to"
      "have-to"
      "short"
      "uz"
      "*My sister is a nurse. She **has to** work at night.* Bu uning tanlovi emas, ishi shunday. *Have to* xuddi *have* kabi oʻzgaradi: *I have to, she has to*. Oʻtgan zamonda *had to*. Savolga *do* kerak: ***Do** you **have to** go?* *Must* deyarli shu maʼnoda, lekin *to* siz: *I **must go**.*"
      ["I have to get up at six tomorrow.", "We had to wait for an hour."]
      { l1_contrast = "*Ketishim kerak* — *I have to go*. *Kerak* oʻzgarmaydi, *have to* esa egaga qarab oʻzgaradi: *she **has** to*. *Kutishga toʻgʻri keldi* — *had to wait*." },
    expl
      "en.gram.modal.have-to"
      "have-to"
      "why"
      "en"
      "Two words, because the push comes from two sides. *Must* often comes from the speaker: *I must phone my mother*, I feel it myself. *Have to* comes from outside: a law, a boss, a timetable. In everyday talk *have to* covers both, so when you are not sure, take *have to*. *Must* is a word like *can*: no *-s*, no *do*, no *to*. It also has no past, so about yesterday there is only *had to*. *Have to* is an ordinary verb, and that is why it needs *do* like *want* or *live*."
      []
      {},
    expl
      "en.gram.modal.have-to"
      "have-to"
      "why"
      "ru"
      "Слов два, потому что и толчок бывает с двух сторон. *Must* часто идёт от самого говорящего: *I must phone my mother*, я сам так чувствую. *Have to* идёт снаружи: закон, начальник, расписание. В обычном разговоре *have to* годится для обоих случаев, поэтому, если сомневаетесь, берите его. *Must* устроен как *can*: ни *-s*, ни *do*, ни *to*. Прошедшего у него тоже нет, и о вчерашнем дне говорят только *had to*. А *have to* — обычный глагол, поэтому *do* ему нужно так же, как *want* или *live*."
      []
      {},
    expl
      "en.gram.modal.have-to"
      "have-to"
      "why"
      "uz"
      "Soʻz ikkita, chunki majburlash ham ikki tomondan keladi. *Must* koʻpincha gapiruvchining oʻzidan chiqadi: *I must phone my mother*, oʻzim shuni his qilaman. *Have to* tashqaridan keladi: qonun, boshliq, jadval. Kundalik nutqda *have to* ikkalasiga ham yaraydi, shuning uchun ikkilansangiz, shuni oling. *Must* xuddi *can* kabi: *-s* ham, *do* ham, *to* ham yoʻq. Oʻtgan zamoni ham yoʻq, kecha haqida faqat *had to* deyiladi. *Have to* esa oddiy feʼl, shuning uchun unga *want* yoki *live* kabi *do* kerak."
      []
      {},
    # mustn't и don't have to: нельзя и не обязательно
    expl
      "en.gram.modal.mustnt-dont-have-to"
      "mustnt-dont-have-to"
      "short"
      "en"
      "*It's a secret. You **mustn't** tell anyone.* Don't do it. *It's Sunday. You **don't have to** get up early.* You can stay in bed, or get up if you like: you choose. *Must* and *have to* are close, but with *not* they part: one closes the door, the other leaves it open."
      ["You mustn't touch this wire. It's dangerous.", "You don't have to come. It's only an idea."]
      {},
    expl
      "en.gram.modal.mustnt-dont-have-to"
      "mustnt-dont-have-to"
      "short"
      "ru"
      "*It's a secret. You **mustn't** tell anyone.* Нельзя. *It's Sunday. You **don't have to** get up early.* Можно спать, а можно и встать: выбирать вам. *Must* и *have to* близки, но с *not* расходятся: одно закрывает дверь, другое оставляет её открытой."
      ["You mustn't touch this wire. It's dangerous.", "You don't have to come. It's only an idea."]
      { l1_contrast = "Ловушка в слове «должен». «Ты не должен платить» по-русски может значить и «не обязан», и «не смей». В английском надо выбрать: *don't have to* или *mustn't*." },
    expl
      "en.gram.modal.mustnt-dont-have-to"
      "mustnt-dont-have-to"
      "short"
      "uz"
      "*It's a secret. You **mustn't** tell anyone.* Mumkin emas. *It's Sunday. You **don't have to** get up early.* Uxlasangiz ham boʻladi, tursangiz ham: tanlov sizda. *Must* va *have to* yaqin, lekin *not* bilan ajraladi: biri eshikni yopadi, ikkinchisi ochiq qoldiradi."
      ["You mustn't touch this wire. It's dangerous.", "You don't have to come. It's only an idea."]
      { l1_contrast = "*Shart emas* — *don't have to*, *mumkin emas* — *mustn't*. Oʻzbekchada bular ikki xil soʻz, shu farqni inglizchaga olib oʻting." },
    expl
      "en.gram.modal.mustnt-dont-have-to"
      "mustnt-dont-have-to"
      "why"
      "en"
      "The two words hold *not* in different places. In *mustn't* the duty stays and *not* goes to the action: *you must + not tell*, it is your duty not to tell. In *don't have to* the word *not* removes the duty itself: *not + have to*, nobody makes you. So *You **don't have to** eat it* is kind, and *You **mustn't** eat it* is a warning. For «no need» there are also *don't need to* and British *needn't*. For «not allowed» people often say *can't*: *You can't park here.*"
      []
      {},
    expl
      "en.gram.modal.mustnt-dont-have-to"
      "mustnt-dont-have-to"
      "why"
      "ru"
      "*Not* в этих двух словах относится к разному. В *mustn't* долг остаётся, а *not* уходит к действию: *you must + not tell*, твой долг — не говорить. В *don't have to* слово *not* убирает сам долг: *not + have to*, никто не заставляет. Поэтому *You **don't have to** eat it* звучит заботливо, а *You **mustn't** eat it* — предупреждение. «Не нужно» можно сказать ещё *don't need to* или, по-британски, *needn't*. А «нельзя» часто передают через *can't*: *You can't park here.*"
      []
      {},
    expl
      "en.gram.modal.mustnt-dont-have-to"
      "mustnt-dont-have-to"
      "why"
      "uz"
      "Bu ikki soʻzda *not* har xil narsaga tegishli. *Mustn't* da burch qoladi, *not* esa harakatga oʻtadi: *you must + not tell*, burching — aytmaslik. *Don't have to* da *not* burchning oʻzini olib tashlaydi: *not + have to*, hech kim majburlamaydi. Shuning uchun *You **don't have to** eat it* mehribon gap, *You **mustn't** eat it* esa ogohlantirish. «Shart emas» uchun *don't need to* va britancha *needn't* ham bor. «Mumkin emas» koʻpincha *can't* bilan aytiladi: *You can't park here.*"
      []
      {},
    # may и might: может быть
    expl
      "en.gram.modal.may-might"
      "may-might"
      "short"
      "en"
      "*Where's Timur? — I'm not sure. He **may be** in the garden, or he **might be** asleep.* *May* and *might* mean: it's possible, I don't know. After them comes the first form, without *to*. *Maybe* is another word. It stands at the beginning: ***Maybe** he's in the garden.*"
      ["Take an umbrella. It might rain.", "Maybe she's at home. She may be at home."]
      {},
    expl
      "en.gram.modal.may-might"
      "may-might"
      "short"
      "ru"
      "*Where's Timur? — I'm not sure. He **may be** in the garden, or he **might be** asleep.* *May* и *might* значат: возможно, я не знаю. После них идёт первая форма, без *to*. *Maybe* — отдельное слово. Оно стоит в начале: ***Maybe** he's in the garden.*"
      ["Take an umbrella. It might rain.", "Maybe she's at home. She may be at home."]
      { l1_contrast = "«Может пойти дождь» так и тянет сказать через *can*. Но это «возможно», а не «умеет»: *It **might** rain*. «Может быть» в начале фразы — *maybe*." },
    expl
      "en.gram.modal.may-might"
      "may-might"
      "short"
      "uz"
      "*Where's Timur? — I'm not sure. He **may be** in the garden, or he **might be** asleep.* *May* va *might*: ehtimol, bilmayman. Ulardan keyin birinchi shakl keladi, *to* siz. *Maybe* boshqa soʻz. U gap boshida turadi: ***Maybe** he's in the garden.*"
      ["Take an umbrella. It might rain.", "Maybe she's at home. She may be at home."]
      { l1_contrast = "*Balki*, *ehtimol* gap boshida — *maybe*. Feʼl ichida *-sa kerak*, *-shi mumkin* boʻlsa — *may* yoki *might*: *It **might** rain*." },
    expl
      "en.gram.modal.may-might"
      "may-might"
      "why"
      "en"
      "With *will* I am sure: *It will rain.* With *might* I leave room: *It might rain*, and it might not. *May* and *might* are nearly the same here, and *could* works too: *It could rain.* But *can* doesn't: *can* says what is possible in general, *It can be very cold in January*, not what will perhaps happen tonight. The negative shows a real difference in meaning: *He **might not** come* means perhaps he won't, while *He **can't** come* means it is impossible for him. *May not* and *might not* have no everyday short form."
      []
      {},
    expl
      "en.gram.modal.may-might"
      "may-might"
      "why"
      "ru"
      "С *will* я уверен: *It will rain.* С *might* оставляю место для другого: *It might rain*, а может, и нет. *May* и *might* здесь почти одинаковы, годится и *could*: *It could rain.* А вот *can* — нет: он говорит о том, что бывает вообще, *It can be very cold in January*, а не о том, что, возможно, случится вечером. В отрицании разница видна сразу: *He **might not** come* — может, и не придёт, *He **can't** come* — не сможет. Коротких форм в обычной речи у *may not* и *might not* нет."
      []
      {},
    expl
      "en.gram.modal.may-might"
      "may-might"
      "why"
      "uz"
      "*Will* bilan ishonchim komil: *It will rain.* *Might* bilan boshqa ehtimolga joy qoldiraman: *It might rain*, balki yogʻmas ham. *May* va *might* bu yerda deyarli bir xil, *could* ham boʻladi: *It could rain.* *Can* esa boʻlmaydi: u umuman boʻlib turadigan narsani aytadi, *It can be very cold in January*, bugun kechqurun balki boʻladigan ishni emas. Inkorda farq darrov koʻrinadi: *He **might not** come* — balki kelmas, *He **can't** come* — kela olmaydi. Kundalik nutqda *may not* va *might not* ning qisqa shakli yoʻq."
      []
      {},
    # must и can't: вывод
    expl
      "en.gram.modal.must-cant"
      "must-cant"
      "short"
      "en"
      "*She worked all night. She **must be** tired.* I don't know it, but everything says so. *She slept ten hours. She **can't be** tired.* That is impossible. Here *must* isn't a duty and *can't* isn't about ability: both are conclusions. *Be* stays: *must **be** tired*."
      ["You've been on the bus all day. You must be tired.", "He can't be at work. It's Sunday."]
      {},
    expl
      "en.gram.modal.must-cant"
      "must-cant"
      "short"
      "ru"
      "*She worked all night. She **must be** tired.* Точно я не знаю, но всё на это указывает. *She slept ten hours. She **can't be** tired.* Быть такого не может. Здесь *must* не про обязанность, а *can't* не про умение: это вывод. *Be* не выпадает: *must **be** tired*."
      ["You've been on the bus all day. You must be tired.", "He can't be at work. It's Sunday."]
      { l1_contrast = "«Он, должно быть, дома» — *He must be at home*. «Не может быть, чтобы он был дома» — *He can't be at home*. По-русски это целые обороты, в английском одно слово перед глаголом." },
    expl
      "en.gram.modal.must-cant"
      "must-cant"
      "short"
      "uz"
      "*She worked all night. She **must be** tired.* Aniq bilmayman, lekin hammasi shuni koʻrsatyapti. *She slept ten hours. She **can't be** tired.* Bunday boʻlishi mumkin emas. Bu yerda *must* majburiyat emas, *can't* esa qobiliyat emas: bu xulosa. *Be* tushib qolmaydi: *must **be** tired*."
      ["You've been on the bus all day. You must be tired.", "He can't be at work. It's Sunday."]
      { l1_contrast = "*Charchagan boʻlsa kerak* — *must be tired*. *Charchagan boʻlishi mumkin emas* — *can't be tired*. *Kerak* bu yerda ham majburiyat emas, xulosa." },
    expl
      "en.gram.modal.must-cant"
      "must-cant"
      "why"
      "en"
      "*Is* is for what we know, *must be* for what we work out. *He **is** at home*: I can see him. *He **must be** at home*: the light is on. So *must* sounds less sure than plain *is*, although the word looks strong. The opposite of this *must* is *can't*: the facts don't allow it. In America people also say *must not be*: *He must not be hungry.* If the facts point both ways, take *might*: *He **might be** at home, let's ring.*"
      []
      {},
    expl
      "en.gram.modal.must-cant"
      "must-cant"
      "why"
      "ru"
      "*Is* говорит о том, что мы знаем, *must be* — о том, что мы вывели. *He **is** at home*: я его вижу. *He **must be** at home*: горит свет. Поэтому *must* звучит менее уверенно, чем простое *is*, хотя слово кажется сильным. Обратное к такому *must* — *can't*: факты этого не допускают. В Америке говорят и *must not be*: *He must not be hungry.* А если факты тянут в обе стороны, берём *might*: *He **might be** at home, let's ring.*"
      []
      {},
    expl
      "en.gram.modal.must-cant"
      "must-cant"
      "why"
      "uz"
      "*Is* biz bilgan narsa haqida, *must be* esa oʻzimiz chiqargan xulosa haqida. *He **is** at home*: uni koʻryapman. *He **must be** at home*: chiroq yoniq. Shuning uchun *must* oddiy *is* dan kamroq ishonch bildiradi, garchi soʻz kuchli koʻrinsa ham. Bunday *must* ning teskarisi — *can't*: dalillar bunga yoʻl qoʻymaydi. Amerikada *must not be* ham deyishadi: *He must not be hungry.* Dalillar ikki tomonga tortsa, *might* olamiz: *He **might be** at home, let's ring.*"
      []
      {},
    # could you, would you: вежливая просьба
    expl
      "en.gram.modal.polite-requests"
      "polite-requests"
      "short"
      "en"
      "***Could you** help me, please? **Would you** open the door?* I want the other person to do something. ***Could I** use your phone? **May I** come in?* I want to do something myself and ask if it's all right. The verb is in its first form, without *to*."
      ["Could you open the window, please?", "Could I use your phone?"]
      {},
    expl
      "en.gram.modal.polite-requests"
      "polite-requests"
      "short"
      "ru"
      "***Could you** help me, please? **Would you** open the door?* Я прошу, чтобы что-то сделал собеседник. ***Could I** use your phone? **May I** come in?* Я хочу сделать что-то сам и спрашиваю разрешения. Глагол стоит в первой форме, без *to*."
      ["Could you open the window, please?", "Could I use your phone?"]
      { l1_contrast = "По-русски вежливость часто даёт частица «не»: «Не могли бы вы…» В английском *not* не нужно: *Could you…?*, а не *Couldn't you…?*" },
    expl
      "en.gram.modal.polite-requests"
      "polite-requests"
      "short"
      "uz"
      "***Could you** help me, please? **Would you** open the door?* Suhbatdoshdan biror ish qilishini soʻrayman. ***Could I** use your phone? **May I** come in?* Oʻzim biror ish qilmoqchiman va ruxsat soʻrayman. Feʼl birinchi shaklda, *to* siz."
      ["Could you open the window, please?", "Could I use your phone?"]
      { l1_contrast = "Oʻzbekchada muloyimlikni *-ib yubora olasizmi*, *-sangiz* beradi. Inglizchada shu ishni *could* va *would* bajaradi: *Could you help me?*" },
    expl
      "en.gram.modal.polite-requests"
      "polite-requests"
      "why"
      "en"
      "*Open the window* is an order, even with *please*. A question gives the other person a way to say no, and that is what makes it polite. *Could* is one step further from the present than *can*, and the distance sounds softer: *Can you* to a friend, *Could you* to a stranger. *Would you* asks if the person is willing, so it only goes with *you*: *Would I use your phone?* makes no sense. *May* asks for permission, so it goes with *I* and *we*: nobody asks *May you help me?*"
      []
      {},
    expl
      "en.gram.modal.polite-requests"
      "polite-requests"
      "why"
      "ru"
      "*Open the window* — это приказ, даже с *please*. Вопрос оставляет собеседнику возможность отказаться, в этом и вежливость. *Could* на шаг дальше от настоящего, чем *can*, и это расстояние звучит мягче: другу *Can you*, незнакомому *Could you*. *Would you* спрашивает, согласен ли человек, поэтому стоит только с *you*: *Would I use your phone?* не имеет смысла. *May* спрашивает разрешения, поэтому идёт с *I* и *we*: *May you help me?* не говорят."
      []
      {},
    expl
      "en.gram.modal.polite-requests"
      "polite-requests"
      "why"
      "uz"
      "*Open the window* — buyruq, *please* bilan ham. Savol suhbatdoshga rad etish imkonini beradi, muloyimlik ham shunda. *Could* hozirgi zamondan *can* ga qaraganda bir qadam uzoqroq, bu masofa yumshoqroq eshitiladi: doʻstga *Can you*, notanishga *Could you*. *Would you* odam rozimi deb soʻraydi, shuning uchun faqat *you* bilan keladi: *Would I use your phone?* maʼnosiz. *May* ruxsat soʻraydi, shuning uchun *I* va *we* bilan keladi: *May you help me?* deyilmaydi."
      []
      {},
  ],
} | s.File
