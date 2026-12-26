# CEFR A2 core, batch 11: explanations (docs/02, «Объяснение»).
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
    # if I had known, I would have come
    expl
      "en.gram.conditional.third"
      "conditional-third"
      "short"
      "en"
      "*I didn't set the alarm, and I missed the plane. **If I had set** the alarm, I **wouldn't have missed** it.* It is too late to change anything, we only imagine another past. After *if* comes *had* and the third form. In the other part comes *would have* and the third form. What happened turns round: *didn't set* becomes *had set*, *missed* becomes *wouldn't have missed*."
      ["If you had called, I would have waited.", "She wouldn't have fallen if she had worn boots."]
      {},
    expl
      "en.gram.conditional.third"
      "conditional-third"
      "short"
      "ru"
      "*I didn't set the alarm, and I missed the plane. **If I had set** the alarm, I **wouldn't have missed** it.* Изменить уже ничего нельзя, мы только представляем другое прошлое. После *if* идёт *had* и третья форма. В другой части — *would have* и третья форма. Факты переворачиваются: *didn't set* становится *had set*, *missed* — *wouldn't have missed*."
      ["If you had called, I would have waited.", "She wouldn't have fallen if she had worn boots."]
      { l1_contrast = "«Если бы я знал, я бы пришёл»: по-русски «бы» стоит в обеих частях и не говорит о времени. В английском *would* только в одной, а прошлое видно сразу: *if I **had known***." },
    expl
      "en.gram.conditional.third"
      "conditional-third"
      "short"
      "uz"
      "*I didn't set the alarm, and I missed the plane. **If I had set** the alarm, I **wouldn't have missed** it.* Endi hech narsani oʻzgartirib boʻlmaydi, biz faqat boshqa oʻtmishni tasavvur qilamiz. *If* dan keyin *had* va uchinchi shakl keladi. Boshqa qismda *would have* va uchinchi shakl. Haqiqat teskari boʻladi: *didn't set* — *had set*, *missed* — *wouldn't have missed*."
      ["If you had called, I would have waited.", "She wouldn't have fallen if she had worn boots."]
      { l1_contrast = "*Bilganimda, kelgan boʻlardim*: *-ganimda* — *if I **had known***, *kelgan boʻlardim* — *I **would have come***. Oʻzbekchada ham ikki qism ikki xil." },
    expl
      "en.gram.conditional.third"
      "conditional-third"
      "why"
      "en"
      "English shows distance from reality with a step back in time. For an unreal present we take one step: *If I **knew** her number, I would call.* For an unreal past the past is already taken, so we step back once more: *If I **had known** her number, I would have called.* That is why *had* is here, although nothing happened «before» anything. *Would have* can change its first word: *I **could have called*** means it was possible, *I **might have called*** means perhaps. And *'d* hides two words: *If **I'd** known* is *had*, ***I'd** have called* is *would*."
      []
      {},
    expl
      "en.gram.conditional.third"
      "conditional-third"
      "why"
      "ru"
      "Расстояние от реальности английский показывает шагом назад во времени. Для нереального настоящего хватает одного шага: *If I **knew** her number, I would call.* Для нереального прошлого сама форма прошедшего уже занята, поэтому шагаем ещё раз: *If I **had known** her number, I would have called.* Вот откуда здесь *had*, хотя ничего «раньше другого» не было. В *would have* первое слово меняется: *I **could have called*** — была возможность, *I **might have called*** — может быть. А в *'d* прячутся два слова: *If **I'd** known* — это *had*, ***I'd** have called* — *would*."
      []
      {},
    expl
      "en.gram.conditional.third"
      "conditional-third"
      "why"
      "uz"
      "Ingliz tili haqiqatdan uzoqlikni zamonda bir qadam orqaga qaytish bilan koʻrsatadi. Noreal hozir uchun bir qadam yetadi: *If I **knew** her number, I would call.* Noreal oʻtmish uchun oʻtgan zamon shakli band, shuning uchun yana bir qadam qoʻyamiz: *If I **had known** her number, I would have called.* *Had* shundan, garchi hech narsa «boshqasidan oldin» boʻlmagan boʻlsa ham. *Would have* ning birinchi soʻzi oʻzgarishi mumkin: *I **could have called*** — imkon bor edi, *I **might have called*** — balki. *'d* esa ikki soʻzni yashiradi: *If **I'd** known* — *had*, ***I'd** have called* — *would*."
      []
      {},
    # if I had slept, I wouldn't be tired now
    expl
      "en.gram.conditional.mixed"
      "conditional-mixed"
      "short"
      "en"
      "*I didn't sleep last night, and I'm tired now. **If I had slept** last night, I **wouldn't be** tired now.* The reason is in the past, so after *if* comes *had slept*. The result is here now, so in the other part comes *would be*, without *have*. Compare: *I **wouldn't have been** tired yesterday.* Look at the time words and choose each part on its own."
      ["If I had brought a coat, I wouldn't be cold now.", "If he had saved his money, he would have a car today."]
      {},
    expl
      "en.gram.conditional.mixed"
      "conditional-mixed"
      "short"
      "ru"
      "*I didn't sleep last night, and I'm tired now. **If I had slept** last night, I **wouldn't be** tired now.* Причина в прошлом, поэтому после *if* идёт *had slept*. Результат сейчас, поэтому в другой части *would be*, без *have*. Сравните: *I **wouldn't have been** tired yesterday.* Смотрите на слова времени и выбирайте каждую часть отдельно."
      ["If I had brought a coat, I wouldn't be cold now.", "If he had saved his money, he would have a car today."]
      { l1_contrast = "«Если бы я выспался, я бы сейчас не хотел спать, а вчера не опоздал бы»: русское «бы» не показывает время. В английском его надо показать: *wouldn't **be*** сейчас, *wouldn't **have been*** вчера." },
    expl
      "en.gram.conditional.mixed"
      "conditional-mixed"
      "short"
      "uz"
      "*I didn't sleep last night, and I'm tired now. **If I had slept** last night, I **wouldn't be** tired now.* Sabab oʻtmishda, shuning uchun *if* dan keyin *had slept* keladi. Natija hozir, shuning uchun boshqa qismda *have* siz *would be*. Solishtiring: *I **wouldn't have been** tired yesterday.* Vaqt soʻzlariga qarang va har bir qismni alohida tanlang."
      ["If I had brought a coat, I wouldn't be cold now.", "If he had saved his money, he would have a car today."]
      { l1_contrast = "*Uxlaganimda, hozir charchamagan boʻlardim*: oʻzbekchada *hozir* soʻzi yetadi. Inglizchada feʼl ham koʻrsatadi: hozir — *wouldn't **be***, kecha — *wouldn't **have been***." },
    expl
      "en.gram.conditional.mixed"
      "conditional-mixed"
      "why"
      "en"
      "The two patterns with *would* aren't two closed boxes. Each half only answers its own question: when is it? A half about now looks one step back, *had → I **had** a car*, *would **be***. A half about the past looks two steps back, ***had had***, *would **have been***. Usually both halves share a time, and we get the well-known pairs. But life often mixes them: you did something then, and you live with it today. The other mix exists too: *If I **were** braver, I **would have said** no yesterday.* I'm not brave in general, and yesterday it showed."
      []
      {},
    expl
      "en.gram.conditional.mixed"
      "conditional-mixed"
      "why"
      "ru"
      "Две схемы с *would* — это не две закрытые коробки. Каждая половина отвечает только на свой вопрос: когда это? Половина о настоящем делает шаг назад: *I **had** a car*, *would **be***. Половина о прошлом делает два шага: ***had had***, *would **have been***. Чаще обе половины об одном времени, и получаются знакомые пары. Но в жизни они смешиваются: что-то сделано тогда, а живём с этим сегодня. Бывает и наоборот: *If I **were** braver, I **would have said** no yesterday.* Я вообще несмелый, и вчера это сказалось."
      []
      {},
    expl
      "en.gram.conditional.mixed"
      "conditional-mixed"
      "why"
      "uz"
      "*Would* li ikki qolip ikkita yopiq quti emas. Har bir yarmi faqat oʻz savoliga javob beradi: bu qachon? Hozir haqidagi yarmi bir qadam orqaga qaytadi: *I **had** a car*, *would **be***. Oʻtmish haqidagi yarmi ikki qadam qaytadi: ***had had***, *would **have been***. Koʻpincha ikkala yarmi bir vaqtda boʻladi va tanish juftliklar chiqadi. Lekin hayotda ular aralashadi: oʻshanda bir ish qilingan, bugun esa shu bilan yashaymiz. Teskarisi ham boʻladi: *If I **were** braver, I **would have said** no yesterday.* Men umuman jasur emasman, kecha shu bilindi."
      []
      {},
    # I wish I had listened
    expl
      "en.gram.conditional.wish-past"
      "conditional-wish-past"
      "short"
      "en"
      "*I ate six cakes, and now I feel ill. I **wish I hadn't eaten** so many.* You are sorry about something that is already over. After *wish* comes *had* and the third form, and the wish is the opposite of the fact: *ate → **hadn't** eaten, didn't listen → **had** listened*. *If only* says the same, but louder: ***If only** I had listened!*"
      ["I wish I had listened to you.", "If only we hadn't sold the car!"]
      {},
    expl
      "en.gram.conditional.wish-past"
      "conditional-wish-past"
      "short"
      "ru"
      "*I ate six cakes, and now I feel ill. I **wish I hadn't eaten** so many.* Вы жалеете о том, что уже прошло. После *wish* идёт *had* и третья форма, а желание обратно факту: *ate → **hadn't** eaten, didn't listen → **had** listened*. *If only* говорит то же, но сильнее: ***If only** I had listened!*"
      ["I wish I had listened to you.", "If only we hadn't sold the car!"]
      { l1_contrast = "«Жаль, что я не послушал» — в русском факт с «не», а в английском желание без него: *I wish I **had listened***. «Лучше бы я не ел» совпадает: *I wish I **hadn't eaten***." },
    expl
      "en.gram.conditional.wish-past"
      "conditional-wish-past"
      "short"
      "uz"
      "*I ate six cakes, and now I feel ill. I **wish I hadn't eaten** so many.* Siz oʻtib ketgan narsadan afsusdasiz. *Wish* dan keyin *had* va uchinchi shakl keladi, istak esa haqiqatning teskarisi: *ate → **hadn't** eaten, didn't listen → **had** listened*. *If only* ham shuni aytadi, faqat kuchliroq: ***If only** I had listened!*"
      ["I wish I had listened to you.", "If only we hadn't sold the car!"]
      { l1_contrast = "*Qani edi, quloq solgan boʻlsam* — *I wish I **had listened***. *Afsus, quloq solmadim* desangiz, inkor yoʻqoladi: *I wish I **had***." },
    expl
      "en.gram.conditional.wish-past"
      "conditional-wish-past"
      "why"
      "en"
      "*Wish* works like the *if* part of a sentence whose second half stays silent: *I wish I **had taken** a photo* is *If I **had taken** a photo, …* and a sigh. So the same steps back apply. One step for now: *I wish I **had** a camera* (I have none today). Two steps for the past: *I wish I **had had** a camera* (yesterday, at the wedding). The first word *wish* doesn't move the rest: *I **wished** I had a brother* is about the time when I was wishing. And *would* after *wish* has its own job, complaints about others: *I wish they **would** stop.*"
      []
      {},
    expl
      "en.gram.conditional.wish-past"
      "conditional-wish-past"
      "why"
      "ru"
      "*Wish* работает как часть с *if*, вторая половина которой промолчала: *I wish I **had taken** a photo* — это *If I **had taken** a photo, …* и вздох. Поэтому и шаги назад те же. Один шаг для настоящего: *I wish I **had** a camera* (сегодня её нет). Два шага для прошлого: *I wish I **had had** a camera* (вчера, на свадьбе). Само слово *wish* остальное не сдвигает: *I **wished** I had a brother* — о том времени, когда я этого хотел. А *would* после *wish* занято другим, жалобами на других: *I wish they **would** stop.*"
      []
      {},
    expl
      "en.gram.conditional.wish-past"
      "conditional-wish-past"
      "why"
      "uz"
      "*Wish* *if* li qismga oʻxshaydi, faqat ikkinchi yarmi aytilmaydi: *I wish I **had taken** a photo* — bu *If I **had taken** a photo, …* va bir xoʻrsinish. Shuning uchun orqaga qadamlar ham oʻsha. Hozir uchun bir qadam: *I wish I **had** a camera* (bugun yoʻq). Oʻtmish uchun ikki qadam: *I wish I **had had** a camera* (kecha, toʻyda). *Wish* soʻzining oʻzi qolganini surmaydi: *I **wished** I had a brother* — men orzu qilgan vaqt haqida. *Wish* dan keyingi *would* ning esa oʻz ishi bor, boshqalardan shikoyat: *I wish they **would** stop.*"
      []
      {},
    # should have done
    expl
      "en.gram.modal.should-have"
      "modal-should-have"
      "short"
      "en"
      "*The box fell and broke. You **should have used** two hands. You **shouldn't have run** with it.* *Should have used*: it was a good idea, but you didn't do it. *Shouldn't have run*: you did it, and it was a mistake. After *should have* comes the third form. For now and the future there is no *have*: *You **should use** two hands.*"
      ["You should have told me.", "I shouldn't have eaten so much."]
      {},
    expl
      "en.gram.modal.should-have"
      "modal-should-have"
      "short"
      "ru"
      "*The box fell and broke. You **should have used** two hands. You **shouldn't have run** with it.* *Should have used*: так было бы правильно, но вы этого не сделали. *Shouldn't have run*: вы это сделали, и зря. После *should have* идёт третья форма. О настоящем и будущем говорим без *have*: *You **should use** two hands.*"
      ["You should have told me.", "I shouldn't have eaten so much."]
      { l1_contrast = "«Надо было позвонить», «зря я съел»: по-русски это разные слова, а в английском одна форма: *should have called, shouldn't have eaten*." },
    expl
      "en.gram.modal.should-have"
      "modal-should-have"
      "short"
      "uz"
      "*The box fell and broke. You **should have used** two hands. You **shouldn't have run** with it.* *Should have used*: shunday qilish toʻgʻri edi, lekin qilmadingiz. *Shouldn't have run*: qildingiz, va bu xato edi. *Should have* dan keyin uchinchi shakl keladi. Hozir va kelajak haqida *have* siz: *You **should use** two hands.*"
      ["You should have told me.", "I shouldn't have eaten so much."]
      { l1_contrast = "*Qoʻngʻiroq qilish kerak edi* — *should have called*. *Yemasligim kerak edi* — *shouldn't have eaten*: *edi* oʻrnida *have*." },
    expl
      "en.gram.modal.should-have"
      "modal-should-have"
      "why"
      "en"
      "*Should* has no past form of its own: *you should came* doesn't exist. To send it into the past, English adds *have*: *should have come*. In speech it sounds like *should've* or even *shoulda*, and because of that people write *should of* by mistake. The meaning is always turned round: from *you **should have** called* I know that there was no call. The same form speaks about things that are late: *It's ten. The bus **should have come** by now.* It was expected, and it isn't here."
      []
      {},
    expl
      "en.gram.modal.should-have"
      "modal-should-have"
      "why"
      "ru"
      "У *should* нет своего прошедшего: *you should came* не бывает. Чтобы отправить его в прошлое, английский добавляет *have*: *should have come*. В речи это звучит как *should've* или даже *shoulda*, поэтому многие по ошибке пишут *should of*. Смысл всегда перевёрнут: из *you **should have** called* ясно, что звонка не было. Той же формой говорят о том, что опаздывает: *It's ten. The bus **should have come** by now.* Его ждали, а его нет."
      []
      {},
    expl
      "en.gram.modal.should-have"
      "modal-should-have"
      "why"
      "uz"
      "*Should* ning oʻz oʻtgan zamoni yoʻq: *you should came* degan narsa yoʻq. Uni oʻtmishga yuborish uchun ingliz tili *have* qoʻshadi: *should have come*. Nutqda bu *should've*, hatto *shoulda* boʻlib eshitiladi, shuning uchun koʻpchilik xato qilib *should of* deb yozadi. Maʼno doim teskari: *you **should have** called* dan qoʻngʻiroq boʻlmagani koʻrinadi. Kechikayotgan narsalar haqida ham shu shakl: *It's ten. The bus **should have come** by now.* Uni kutishgan, u esa yoʻq."
      []
      {},
    # must have, can't have, might have done
    expl
      "en.gram.modal.must-cant-have"
      "modal-must-cant-have"
      "short"
      "en"
      "*The street is wet. It **must have rained**. Timur isn't here yet. He **might have missed** the bus. He **can't have forgotten**: I called him an hour ago.* You didn't see it, you guess from what you know. Sure it happened: *must have*. Sure it didn't: *can't have*. Only perhaps: *might have* or *may have*. Then the third form."
      ["You must have left it at school.", "She can't have seen us."]
      {},
    expl
      "en.gram.modal.must-cant-have"
      "modal-must-cant-have"
      "short"
      "ru"
      "*The street is wet. It **must have rained**. Timur isn't here yet. He **might have missed** the bus. He **can't have forgotten**: I called him an hour ago.* Вы этого не видели, а догадываетесь по тому, что знаете. Уверены, что было: *must have*. Уверены, что не было: *can't have*. Только «может быть»: *might have* или *may have*. Дальше третья форма."
      ["You must have left it at school.", "She can't have seen us."]
      { l1_contrast = "«Он, должно быть, ушёл» — *He **must have left***. «Не мог он забыть» — *He **can't have forgotten***. А «ему пришлось уйти» — уже *had to leave*." },
    expl
      "en.gram.modal.must-cant-have"
      "modal-must-cant-have"
      "short"
      "uz"
      "*The street is wet. It **must have rained**. Timur isn't here yet. He **might have missed** the bus. He **can't have forgotten**: I called him an hour ago.* Buni koʻrmagansiz, bilganlaringizdan taxmin qilyapsiz. Boʻlganiga ishonasiz: *must have*. Boʻlmaganiga ishonasiz: *can't have*. Faqat balki: *might have* yoki *may have*. Keyin uchinchi shakl."
      ["You must have left it at school.", "She can't have seen us."]
      { l1_contrast = "*Ketgan boʻlsa kerak* — *must have left*. *Unutgan boʻlishi mumkin emas* — *can't have forgotten*. *Ketgandir* — *might have left*." },
    expl
      "en.gram.modal.must-cant-have"
      "modal-must-cant-have"
      "why"
      "en"
      "*Must have done* is about the speaker's head, not about duty. *He **had to** wait* is a fact: he waited, there was no other way. *He **must have waited*** is a conclusion: I wasn't there, but his cup of tea is empty and the newspaper is read. The opposite of this *must* is *can't*, because the idea is «that isn't possible»: *She **can't have** read it in an hour, it has 900 pages.* British speakers also say *couldn't have*, and Americans often say *must not have*. For a process we add *been* and *-ing*: *I didn't hear you. I **must have been sleeping**.*"
      []
      {},
    expl
      "en.gram.modal.must-cant-have"
      "modal-must-cant-have"
      "why"
      "ru"
      "*Must have done* — это вывод в голове говорящего, а не обязанность. *He **had to** wait* — факт: он ждал, иначе было нельзя. *He **must have waited*** — заключение: меня там не было, но чашка пуста, а газета прочитана. Обратное такому *must* — *can't*, потому что смысл здесь «такого быть не может»: *She **can't have** read it in an hour, it has 900 pages.* Британцы говорят и *couldn't have*, а американцы часто *must not have*. Для процесса добавляем *been* и *-ing*: *I didn't hear you. I **must have been sleeping**.*"
      []
      {},
    expl
      "en.gram.modal.must-cant-have"
      "modal-must-cant-have"
      "why"
      "uz"
      "*Must have done* — gapiruvchining xulosasi, majburiyat emas. *He **had to** wait* — fakt: u kutdi, boshqa iloj yoʻq edi. *He **must have waited*** — xulosa: men u yerda boʻlmaganman, lekin piyola boʻsh, gazeta oʻqilgan. Bunday *must* ning teskarisi — *can't*, chunki maʼno «bunday boʻlishi mumkin emas»: *She **can't have** read it in an hour, it has 900 pages.* Britaniyaliklar *couldn't have* ham deydi, amerikaliklar esa koʻpincha *must not have*. Jarayon uchun *been* va *-ing* qoʻshamiz: *I didn't hear you. I **must have been sleeping**.*"
      []
      {},
    # have something done
    expl
      "en.gram.passive.have-something-done"
      "passive-have-done"
      "short"
      "en"
      "*My tooth hurt, so I went to the dentist and **had it taken out**.* I didn't do it, the dentist did, but I arranged it. The order is fixed: *have*, the thing, the third form: *I **have my hair cut** every month.* *Have* shows the time: *I **had** my hair cut yesterday. I**'m having** it cut now.* If you do it yourself, it is just *I cut my hair*."
      ["I'm having my car repaired.", "She had her photo taken."]
      {},
    expl
      "en.gram.passive.have-something-done"
      "passive-have-done"
      "short"
      "ru"
      "*My tooth hurt, so I went to the dentist and **had it taken out**.* Сделал это не я, а врач, но устроил это я. Порядок твёрдый: *have*, предмет, третья форма: *I **have my hair cut** every month.* Время показывает *have*: *I **had** my hair cut yesterday. I**'m having** it cut now.* Если вы делаете это сами, скажите просто *I cut my hair*."
      ["I'm having my car repaired.", "She had her photo taken."]
      { l1_contrast = "По-русски «я постригся» и «я починил машину» могут значить, что это сделал мастер. В английском *I repaired my car* значит только «сам». Если мастер — *I had my car repaired*." },
    expl
      "en.gram.passive.have-something-done"
      "passive-have-done"
      "short"
      "uz"
      "*My tooth hurt, so I went to the dentist and **had it taken out**.* Buni men emas, shifokor qildi, lekin buni men uyushtirdim. Tartib qatʼiy: *have*, narsa, uchinchi shakl: *I **have my hair cut** every month.* Vaqtni *have* koʻrsatadi: *I **had** my hair cut yesterday. I**'m having** it cut now.* Oʻzingiz qilsangiz, oddiy *I cut my hair* deng."
      ["I'm having my car repaired.", "She had her photo taken."]
      { l1_contrast = "*Sochimni oldirdim, mashinani tuzattirdim*: *-tir-, -dir-* aynan shuni bildiradi. Inglizchada bu qoʻshimcha oʻrnida *have … done*." },
    expl
      "en.gram.passive.have-something-done"
      "passive-have-done"
      "why"
      "en"
      "The third form has a passive meaning here: *my hair **cut*** is *my hair **was cut***, and *have* tells who gets the result. That is why the order matters so much. *I **had cut** my hair* is past perfect: I did it myself, before something else. *I **had** my hair **cut***: somebody else did it for me. In speech *get* often takes the place of *have*: *Get your hair cut!* The same pattern also tells about bad things that nobody ordered: *He **had his bike stolen**.* So *have* only says «this happened to my things», and the situation says if I wanted it."
      []
      {},
    expl
      "en.gram.passive.have-something-done"
      "passive-have-done"
      "why"
      "ru"
      "Третья форма здесь имеет страдательный смысл: *my hair **cut*** — это *my hair **was cut***, а *have* говорит, кому достался результат. Поэтому порядок так важен. *I **had cut** my hair* — это *past perfect*: я постригся сам, раньше чего-то ещё. *I **had** my hair **cut***: меня постригли. В речи вместо *have* часто стоит *get*: *Get your hair cut!* Та же схема рассказывает и о плохом, чего никто не заказывал: *He **had his bike stolen**.* То есть *have* говорит только «это случилось с моими вещами», а хотел ли я этого, видно из ситуации."
      []
      {},
    expl
      "en.gram.passive.have-something-done"
      "passive-have-done"
      "why"
      "uz"
      "Uchinchi shakl bu yerda majhul maʼnoda: *my hair **cut*** — *my hair **was cut***, *have* esa natija kimga tekkanini aytadi. Shuning uchun tartib juda muhim. *I **had cut** my hair* — *past perfect*: oʻzim oldim, boshqa narsadan oldin. *I **had** my hair **cut***: sochimni oldirdim. Nutqda *have* oʻrnida koʻpincha *get* keladi: *Get your hair cut!* Hech kim buyurmagan yomon narsalar haqida ham shu qolip: *He **had his bike stolen**.* Demak, *have* faqat «bu mening narsam bilan boʻldi» deydi, xohlaganim esa vaziyatdan bilinadi."
      []
      {},
  ],
} | s.File
