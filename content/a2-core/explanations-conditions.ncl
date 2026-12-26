# CEFR A2 core, batch 8: explanations (docs/02, «Объяснение»).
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
    # if it rains, we will stay
    expl
      "en.gram.conditional.first"
      "if-present"
      "short"
      "en"
      "*Take a coat. **If it gets** cold, you **will need** it.* It may get cold, or it may not. After *if* we use the present, although we speak about the future. The other part has *will*. You can change the order: *You'll need it **if it gets** cold.* Then there is no comma."
      ["If it snows, the school will be closed.", "I'll help you if I have time."]
      {},
    expl
      "en.gram.conditional.first"
      "if-present"
      "short"
      "ru"
      "*Take a coat. **If it gets** cold, you **will need** it.* Может похолодать, а может и нет. После *if* ставим настоящее, хотя говорим о будущем. В другой части стоит *will*. Порядок можно поменять: *You'll need it **if it gets** cold.* Тогда запятая не нужна."
      ["If it snows, the school will be closed.", "I'll help you if I have time."]
      { l1_contrast = "«Если пойдёт дождь» — по-русски будущее. В английском после *if* настоящее: *if it **rains***. Будущее остаётся в другой половине." },
    expl
      "en.gram.conditional.first"
      "if-present"
      "short"
      "uz"
      "*Take a coat. **If it gets** cold, you **will need** it.* Sovuq boʻlishi ham, boʻlmasligi ham mumkin. Kelasi zamon haqida gapirsak ham, *if* dan keyin hozirgi zamon keladi. Ikkinchi qismda *will* turadi. Tartibni almashtirsa boʻladi: *You'll need it **if it gets** cold.* Shunda vergul kerak emas."
      ["If it snows, the school will be closed.", "I'll help you if I have time."]
      { l1_contrast = "*Yomgʻir yogʻsa*: oʻzbekchada *-sa* da ham kelasi zamon yoʻq. Inglizchada ham shunday: *if it **rains***." },
    expl
      "en.gram.conditional.first"
      "if-present"
      "why"
      "en"
      "The two parts do different jobs. The *if* part sets a condition: we imagine it as already true and look from there. The other part says what will follow, and that is the real news about the future, so *will* belongs there. One *will* is enough for the whole sentence, as with *when* and *before*: *I'll call you **when I get** home.* *When* means that it is sure to happen, *if* means that it may not. In place of *will* there can be *can*, *might* or an order: *If you're hungry, **have** a sandwich.*"
      []
      {},
    expl
      "en.gram.conditional.first"
      "if-present"
      "why"
      "ru"
      "У двух частей разная работа. Часть с *if* ставит условие: мы принимаем его как уже верное и смотрим оттуда. Другая часть говорит, что из этого выйдет, и это настоящая новость о будущем, поэтому *will* живёт там. На всю фразу хватает одного *will*, как и с *when* или *before*: *I'll call you **when I get** home.* *When* значит, что это точно случится, *if* — что может и не случиться. Вместо *will* бывают *can*, *might* или просьба: *If you're hungry, **have** a sandwich.*"
      []
      {},
    expl
      "en.gram.conditional.first"
      "if-present"
      "why"
      "uz"
      "Ikki qismning vazifasi har xil. *If* li qism shart qoʻyadi: biz uni allaqachon rost deb olib, oʻsha yerdan qaraymiz. Ikkinchi qism bundan nima kelib chiqishini aytadi, kelajak haqidagi asosiy yangilik shu, shuning uchun *will* oʻsha yerda turadi. Butun gapga bitta *will* yetadi, *when* va *before* bilan ham shunday: *I'll call you **when I get** home.* *When* — bu aniq boʻladi, *if* — boʻlmasligi ham mumkin. *Will* oʻrnida *can*, *might* yoki buyruq ham keladi: *If you're hungry, **have** a sandwich.*"
      []
      {},
    # if I had wings, I would fly
    expl
      "en.gram.conditional.second"
      "if-past"
      "short"
      "en"
      "*I don't have a car. **If I had** a car, I **would drive** to work.* It isn't true, I'm only imagining it. After *if* the verb goes into the past, but the time is now. The other part has *would*. With *be* both forms are fine: *if I **were** you, if I **was** you*."
      ["If I knew the answer, I would tell you.", "What would you say if you met the president?"]
      {},
    expl
      "en.gram.conditional.second"
      "if-past"
      "short"
      "ru"
      "*I don't have a car. **If I had** a car, I **would drive** to work.* Это неправда, я только представляю. После *if* глагол уходит в прошедшее, но время — сейчас. В другой части стоит *would*. С *be* годятся обе формы: *if I **were** you, if I **was** you*."
      ["If I knew the answer, I would tell you.", "What would you say if you met the president?"]
      { l1_contrast = "«Если бы у меня была машина, я бы ездил»: по-русски «бы» в обеих половинах, и хочется поставить *would* дважды. В английском *would* только одно: *if I **had**, I **would drive***." },
    expl
      "en.gram.conditional.second"
      "if-past"
      "short"
      "uz"
      "*I don't have a car. **If I had** a car, I **would drive** to work.* Bu rost emas, men faqat tasavvur qilyapman. *If* dan keyin feʼl oʻtgan zamonga oʻtadi, lekin vaqt hozir. Ikkinchi qismda *would* turadi. *Be* bilan ikkala shakl ham toʻgʻri: *if I **were** you, if I **was** you*."
      ["If I knew the answer, I would tell you.", "What would you say if you met the president?"]
      { l1_contrast = "*Mashinam boʻlsaydi, haydardim*: *-saydi* — *if I **had***, *-ardim* — *I **would** drive*. Ikkita shakl, xuddi inglizchadagidek." },
    expl
      "en.gram.conditional.second"
      "if-past"
      "why"
      "en"
      "The past form here means distance, not time. *I had a car* is far from today in time. *If I had a car* is far from today in reality. English uses the same step back for both, and for politeness too: *Could you help me?* is one step softer than *can*. Compare: *If I **win** the match, I'll be so happy*: I'm playing tomorrow, it can happen. *If I **won** a million, I'd buy an island*: I'm dreaming. *Would* never goes after *if* here: one half imagines, the other half says what would follow."
      []
      {},
    expl
      "en.gram.conditional.second"
      "if-past"
      "why"
      "ru"
      "Прошедшая форма здесь означает расстояние, а не время. *I had a car* далеко от сегодня по времени. *If I had a car* далеко от сегодня по действительности. Английский делает один и тот же шаг назад в обоих случаях, и ради вежливости тоже: *Could you help me?* на шаг мягче, чем *can*. Сравните: *If I **win** the match, I'll be so happy* — завтра игра, это возможно. *If I **won** a million, I'd buy an island* — я мечтаю. *Would* здесь не ставят после *if*: одна половина представляет, другая говорит, что бы из этого вышло."
      []
      {},
    expl
      "en.gram.conditional.second"
      "if-past"
      "why"
      "uz"
      "Bu yerda oʻtgan zamon shakli vaqtni emas, masofani bildiradi. *I had a car* bugundan vaqt boʻyicha uzoq. *If I had a car* bugundan haqiqat boʻyicha uzoq. Ingliz tili ikkalasida ham bir qadam orqaga chekinadi, muloyimlik uchun ham: *Could you help me?* *can* dan bir qadam yumshoqroq. Solishtiring: *If I **win** the match, I'll be so happy* — ertaga oʻyin, bu mumkin. *If I **won** a million, I'd buy an island* — orzu qilyapman. *Would* bu yerda *if* dan keyin kelmaydi: bir yarmi tasavvur qiladi, ikkinchisi nima boʻlishini aytadi."
      []
      {},
    # I wish I knew
    expl
      "en.gram.conditional.wish"
      "wish-past"
      "short"
      "en"
      "*I'm short. I **wish I were** taller.* I'm sorry that it isn't so. After *wish* the verb takes one step back, as after *if*: *I don't know → I wish I **knew**. I can't → I wish I **could**. It's raining → I wish it **weren't** raining.* The time is still now."
      ["I wish I had a brother.", "I wish it weren't so cold."]
      {},
    expl
      "en.gram.conditional.wish"
      "wish-past"
      "short"
      "ru"
      "*I'm short. I **wish I were** taller.* Жаль, что это не так. После *wish* глагол делает шаг назад, как после *if*: *I don't know → I wish I **knew**. I can't → I wish I **could**. It's raining → I wish it **weren't** raining.* Время при этом — сейчас."
      ["I wish I had a brother.", "I wish it weren't so cold."]
      { l1_contrast = "«Жаль, что я не знаю» и «вот бы знать» — это *I wish I knew*. Осторожно: «жаль, что **не** знаю» с «не», а *I wish I **knew*** без него." },
    expl
      "en.gram.conditional.wish"
      "wish-past"
      "short"
      "uz"
      "*I'm short. I **wish I were** taller.* Afsus, bunday emas. *Wish* dan keyin feʼl *if* dan keyingi kabi bir qadam orqaga chekinadi: *I don't know → I wish I **knew**. I can't → I wish I **could**. It's raining → I wish it **weren't** raining.* Vaqt baribir hozir."
      ["I wish I had a brother.", "I wish it weren't so cold."]
      { l1_contrast = "*Koshki bilsam* — *I wish I knew*. *Koshki* va *-sam* birga *wish* + oʻtgan zamon shaklini beradi." },
    expl
      "en.gram.conditional.wish"
      "wish-past"
      "why"
      "en"
      "*Wish* and *if* tell the same story from two sides. *If I had a dog, I'd be happy* gives the result. *I wish I had a dog* gives only the feeling: I don't have one, and I'm sorry. So the verb after *wish* is always the opposite of the fact: the fact is *I work today*, the wish is *I wish I **didn't** work today*. *Hope* is different, it is about something possible: *I hope it **stops** raining.* You will also hear *I wish you **would** stop*: that asks another person to change something."
      []
      {},
    expl
      "en.gram.conditional.wish"
      "wish-past"
      "why"
      "ru"
      "*Wish* и *if* рассказывают одну историю с двух сторон. *If I had a dog, I'd be happy* называет результат. *I wish I had a dog* — только чувство: собаки нет, и мне жаль. Поэтому глагол после *wish* всегда противоположен факту: факт — *I work today*, желание — *I wish I **didn't** work today*. *Hope* — другое, это о возможном: *I hope it **stops** raining.* Вы услышите и *I wish you **would** stop*: так просят другого человека что-то изменить."
      []
      {},
    expl
      "en.gram.conditional.wish"
      "wish-past"
      "why"
      "uz"
      "*Wish* va *if* bitta voqeani ikki tomondan aytadi. *If I had a dog, I'd be happy* natijani aytadi. *I wish I had a dog* esa faqat hisni: itim yoʻq va afsusdaman. Shuning uchun *wish* dan keyingi feʼl doim haqiqatning teskarisi: haqiqat — *I work today*, istak — *I wish I **didn't** work today*. *Hope* boshqa, u mumkin boʻlgan narsa haqida: *I hope it **stops** raining.* *I wish you **would** stop* ni ham eshitasiz: bu boshqa odamdan biror narsani oʻzgartirishni soʻrash."
      []
      {},
    # unless
    expl
      "en.gram.conditional.unless"
      "unless"
      "short"
      "en"
      "*You can't drive **unless you have** a licence.* You can't drive if you don't have one. *Unless* already has *not* inside: *unless you have = if you **don't** have*. So the verb after it has no *not*. And as after *if*, there is no *will*: *We'll be late unless we **hurry**.*"
      ["You can't get in unless you have a ticket.", "I'll come at six unless you call."]
      {},
    expl
      "en.gram.conditional.unless"
      "unless"
      "short"
      "ru"
      "*You can't drive **unless you have** a licence.* Нельзя водить, если нет прав. В *unless* уже спрятано *not*: *unless you have = if you **don't** have*. Поэтому у глагола после него нет *not*. И, как после *if*, нет *will*: *We'll be late unless we **hurry**.*"
      ["You can't get in unless you have a ticket.", "I'll come at six unless you call."]
      { l1_contrast = "«Если не» и «пока не»: в русском «не» стоит при глаголе, поэтому рука пишет *unless you don't*. В английском «не» уже внутри *unless*." },
    expl
      "en.gram.conditional.unless"
      "unless"
      "short"
      "uz"
      "*You can't drive **unless you have** a licence.* Guvohnomangiz boʻlmasa, haydash mumkin emas. *Unless* ning ichida *not* bor: *unless you have = if you **don't** have*. Shuning uchun undan keyingi feʼlda *not* boʻlmaydi. *If* dan keyingi kabi *will* ham yoʻq: *We'll be late unless we **hurry**.*"
      ["You can't get in unless you have a ticket.", "I'll come at six unless you call."]
      { l1_contrast = "*-masa*: *shoshilmasak* — *unless we hurry*. Oʻzbekchada inkor feʼlda, inglizchada *unless* ning ichida." },
    expl
      "en.gram.conditional.unless"
      "unless"
      "why"
      "en"
      "Think of *unless* as «except if». First you hear the rule, then the one door out of it: *The shop is open every day **unless** it's a holiday.* That is why *unless* often comes second and why the first part is often negative: *You **won't** pass **unless** you study.* It isn't always equal to *if not*. We don't use it when the thing that doesn't happen is itself the reason: *I'll be sad **if** you **don't** come*, not *unless you come*. There is no rule here with an exception, only a result."
      []
      {},
    expl
      "en.gram.conditional.unless"
      "unless"
      "why"
      "ru"
      "Думайте об *unless* как о «кроме случая, когда». Сначала звучит правило, потом единственный выход из него: *The shop is open every day **unless** it's a holiday.* Поэтому *unless* часто стоит во второй половине, а первая часто отрицательная: *You **won't** pass **unless** you study.* С *if not* оно совпадает не всегда. Если причина — само то, что чего-то не случилось, *unless* не годится: *I'll be sad **if** you **don't** come*, а не *unless you come*. Здесь нет правила с исключением, только последствие."
      []
      {},
    expl
      "en.gram.conditional.unless"
      "unless"
      "why"
      "uz"
      "*Unless* ni «faqat … holatdan tashqari» deb oʻylang. Avval qoida, keyin undan chiqadigan bitta eshik: *The shop is open every day **unless** it's a holiday.* Shuning uchun *unless* koʻpincha ikkinchi qismda turadi, birinchi qism esa koʻpincha inkor boʻladi: *You **won't** pass **unless** you study.* U doim ham *if not* ga teng emas. Biror narsaning boʻlmasligi sabab boʻlsa, *unless* yaramaydi: *I'll be sad **if** you **don't** come*, *unless you come* emas. Bu yerda istisnoli qoida yoʻq, faqat natija bor."
      []
      {},
  ],
} | s.File
