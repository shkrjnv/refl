# CEFR A2 core, batch 9: explanations (docs/02, «Объяснение»).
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
    # the passive: is made, was built
    expl
      "en.gram.passive.basic"
      "passive-basic"
      "short"
      "en"
      "*Somebody **stole** my bike. My bike **was stolen**.* We don't know who did it, and the bike is what we talk about. So the bike comes first. The form is *be* and the third form: ***is** made, **are** sold, **was** stolen, **were** found*. *Be* shows the time and agrees with the first word."
      ["This cheese is made in Italy.", "The bridge was built in 1901."]
      {},
    expl
      "en.gram.passive.basic"
      "passive-basic"
      "short"
      "ru"
      "*Somebody **stole** my bike. My bike **was stolen**.* Кто это сделал, неизвестно, и говорим мы о велосипеде. Поэтому велосипед стоит первым. Форма: *be* и третья форма: ***is** made, **are** sold, **was** stolen, **were** found*. *Be* показывает время и согласуется с первым словом."
      ["This cheese is made in Italy.", "The bridge was built in 1901."]
      { l1_contrast = "«Дом построен», «дом строился», «дом построили»: в русском три способа, и часто без глагола-связки. В английском один: *was built*, и *was* пропускать нельзя." },
    expl
      "en.gram.passive.basic"
      "passive-basic"
      "short"
      "uz"
      "*Somebody **stole** my bike. My bike **was stolen**.* Kim qilgani nomaʼlum, gap esa velosiped haqida. Shuning uchun velosiped birinchi turadi. Shakli: *be* va uchinchi shakl: ***is** made, **are** sold, **was** stolen, **were** found*. *Be* zamonni koʻrsatadi va birinchi soʻzga moslashadi."
      ["This cheese is made in Italy.", "The bridge was built in 1901."]
      { l1_contrast = "*Qurilgan, quriladi, oʻgʻirlandi*: oʻzbekchada *-il-*, *-in-* qoʻshimchasi yetadi. Inglizchada bu ishni *be* va uchinchi shakl birga bajaradi." },
    expl
      "en.gram.passive.basic"
      "passive-basic"
      "why"
      "en"
      "An English sentence begins with what it is about. If we are talking about my grandfather, we say *He **built** this house*. If we are talking about the house, we say *This house **was built** in 1950*. The words are nearly the same, only the point of view moves. That is why the passive is so common in news, science and instructions: the result matters there, not the person. When the person does matter, we add *by*: *It was painted **by** a child.* Don't add *by somebody* or *by people*: it says nothing. In questions *be* comes first: ***Was** it made here?*"
      []
      {},
    expl
      "en.gram.passive.basic"
      "passive-basic"
      "why"
      "ru"
      "Английская фраза начинается с того, о чём речь. Говорим о дедушке: *He **built** this house*. Говорим о доме: *This house **was built** in 1950*. Слова почти те же, сдвигается только точка зрения. Поэтому пассива так много в новостях, науке и инструкциях: там важен результат, а не человек. Когда человек важен, добавляем *by*: *It was painted **by** a child.* А *by somebody* и *by people* не нужны: они ничего не сообщают. В вопросе *be* встаёт первым: ***Was** it made here?*"
      []
      {},
    expl
      "en.gram.passive.basic"
      "passive-basic"
      "why"
      "uz"
      "Inglizcha gap nima haqida boʻlsa, oʻshandan boshlanadi. Bobom haqida gapirsak: *He **built** this house*. Uy haqida gapirsak: *This house **was built** in 1950*. Soʻzlar deyarli bir xil, faqat qarash nuqtasi oʻzgaradi. Shuning uchun majhul nisbat yangiliklar, fan va yoʻriqnomalarda koʻp: u yerda odam emas, natija muhim. Odam muhim boʻlsa, *by* qoʻshamiz: *It was painted **by** a child.* *By somebody*, *by people* esa kerak emas: ular hech narsa bildirmaydi. Savolda *be* birinchi turadi: ***Was** it made here?*"
      []
      {},
    # will be done, can be done
    expl
      "en.gram.passive.modal"
      "passive-modal"
      "short"
      "en"
      "*They **will open** the new bridge in May. The new bridge **will be opened** in May.* After *will, can, must, should, have to* the passive takes *be* and the third form. *Be* doesn't change here: never *is*, never *been*. *It **must be** done today. It **can't be** seen from here.*"
      ["This door can't be opened.", "The results will be sent tomorrow."]
      {},
    expl
      "en.gram.passive.modal"
      "passive-modal"
      "short"
      "ru"
      "*They **will open** the new bridge in May. The new bridge **will be opened** in May.* После *will, can, must, should, have to* пассив берёт *be* и третью форму. *Be* здесь не меняется: ни *is*, ни *been*. *It **must be** done today. It **can't be** seen from here.*"
      ["This door can't be opened.", "The results will be sent tomorrow."]
      { l1_contrast = "«Это можно сделать», «дверь нельзя открыть»: по-русски без «быть». В английском *be* обязательно: *it can **be** done, the door can't **be** opened*." },
    expl
      "en.gram.passive.modal"
      "passive-modal"
      "short"
      "uz"
      "*They **will open** the new bridge in May. The new bridge **will be opened** in May.* *Will, can, must, should, have to* dan keyin majhul nisbat *be* va uchinchi shaklni oladi. *Be* bu yerda oʻzgarmaydi: *is* ham, *been* ham emas. *It **must be** done today. It **can't be** seen from here.*"
      ["This door can't be opened.", "The results will be sent tomorrow."]
      { l1_contrast = "*Qilish mumkin, ochib boʻlmaydi* — *can be done, can't be opened*. Oʻzbekchada *-ish mumkin* yetadi, inglizchada *be* tushib qolmasin." },
    expl
      "en.gram.passive.modal"
      "passive-modal"
      "why"
      "en"
      "Each word in *must be washed* has its own work. *Must* says how necessary it is. *Washed* names the action. *Be* tells that the action comes to the thing, not from it. Take *be* out, and the meaning turns round: *The dog **must wash*** means that the dog does the washing. After *must* and *can* a verb always stands in its first form, and the first form of *is* is *be*. You meet this pattern on signs and in instructions: *Children **must be accompanied** by an adult. This medicine **should be kept** in a cool place.*"
      []
      {},
    expl
      "en.gram.passive.modal"
      "passive-modal"
      "why"
      "ru"
      "У каждого слова в *must be washed* своя работа. *Must* говорит, насколько это необходимо. *Washed* называет действие. *Be* сообщает, что действие направлено на предмет, а не исходит от него. Уберите *be*, и смысл перевернётся: *The dog **must wash*** значит, что стирает собака. После *must* и *can* глагол всегда в первой форме, а первая форма от *is* — *be*. Эту схему вы встретите на табличках и в инструкциях: *Children **must be accompanied** by an adult. This medicine **should be kept** in a cool place.*"
      []
      {},
    expl
      "en.gram.passive.modal"
      "passive-modal"
      "why"
      "uz"
      "*Must be washed* dagi har bir soʻzning oʻz ishi bor. *Must* qanchalik zarurligini aytadi. *Washed* harakatni ataydi. *Be* harakat narsadan chiqmay, unga qaratilganini bildiradi. *Be* ni olib tashlasangiz, maʼno teskari boʻladi: *The dog **must wash*** — it oʻzi yuvadi degani. *Must* va *can* dan keyin feʼl doim birinchi shaklda, *is* ning birinchi shakli esa *be*. Bu qolipni yozuvlar va yoʻriqnomalarda uchratasiz: *Children **must be accompanied** by an adult. This medicine **should be kept** in a cool place.*"
      []
      {},
    # he said (that) he was tired
    expl
      "en.gram.reported.statements"
      "reported-statements"
      "short"
      "en"
      "*Laylo: «I**'m** tired. I **can't** come.» Laylo said that she **was** tired and **couldn't** come.* We pass on her words later, so the verbs step back: *am → was, can't → couldn't, will → would, like → liked*. The persons change as well: her *I* is our *she*. *That* can be left out."
      ["She said she was busy.", "He told me he would call."]
      {},
    expl
      "en.gram.reported.statements"
      "reported-statements"
      "short"
      "ru"
      "*Laylo: «I**'m** tired. I **can't** come.» Laylo said that she **was** tired and **couldn't** come.* Мы передаём её слова позже, поэтому глаголы делают шаг назад: *am → was, can't → couldn't, will → would, like → liked*. Меняются и лица: её *I* для нас *she*. *That* можно опустить."
      ["She said she was busy.", "He told me he would call."]
      { l1_contrast = "По-русски время не сдвигается: «сказал, что **занят**», «сказал, что **позвонит**». В английском сдвигается: *said he **was** busy, said he **would** call*." },
    expl
      "en.gram.reported.statements"
      "reported-statements"
      "short"
      "uz"
      "*Laylo: «I**'m** tired. I **can't** come.» Laylo said that she **was** tired and **couldn't** come.* Uning gapini keyinroq yetkazyapmiz, shuning uchun feʼllar bir qadam orqaga chekinadi: *am → was, can't → couldn't, will → would, like → liked*. Shaxslar ham oʻzgaradi: uning *I* si biz uchun *she*. *That* ni tushirib qoldirsa boʻladi."
      ["She said she was busy.", "He told me he would call."]
      { l1_contrast = "*Bandman, dedi*: oʻzbekchada gap odatda oʻzgarmasdan aytiladi. Inglizchada shaxs ham, zamon ham oʻzgaradi: *said he **was** busy*." },
    expl
      "en.gram.reported.statements"
      "reported-statements"
      "why"
      "en"
      "English looks at the words from the moment of telling. Laylo was tired then, and *then* is past, so *was*. That is why *He said he **would** call* doesn't mean *if*: *would* is just *will* seen from later. If nothing has changed, both are right: *She said she **lives** in Bukhara* and *She said she **lived** in Bukhara*. But if the thing is over, or turned out to be wrong, only the past works: *He said it **was** free, but I paid ten dollars.* When you aren't sure, step back: it is never a mistake."
      []
      {},
    expl
      "en.gram.reported.statements"
      "reported-statements"
      "why"
      "ru"
      "Английский смотрит на сказанное из момента рассказа. Лайло устала тогда, а «тогда» — прошлое, поэтому *was*. Вот почему *He said he **would** call* не значит «если бы»: *would* — это просто *will*, увиденное позже. Если ничего не изменилось, верно и то и другое: *She said she **lives** in Bukhara* и *She said she **lived** in Bukhara*. Но если это закончилось или оказалось неправдой, годится только прошедшее: *He said it **was** free, but I paid ten dollars.* Не уверены — делайте шаг назад: это никогда не ошибка."
      []
      {},
    expl
      "en.gram.reported.statements"
      "reported-statements"
      "why"
      "uz"
      "Ingliz tili aytilgan gapga hikoya qilinayotgan paytdan qaraydi. Laylo oʻshanda charchagan edi, «oʻshanda» esa oʻtmish, shuning uchun *was*. *He said he **would** call* ham shart emas: *would* — keyinroqdan koʻringan *will*. Hech narsa oʻzgarmagan boʻlsa, ikkalasi ham toʻgʻri: *She said she **lives** in Bukhara* va *She said she **lived** in Bukhara*. Lekin u tugagan yoki notoʻgʻri chiqqan boʻlsa, faqat oʻtgan zamon: *He said it **was** free, but I paid ten dollars.* Ikkilansangiz, bir qadam orqaga cheking: bu hech qachon xato emas."
      []
      {},
    # say and tell
    expl
      "en.gram.reported.say-tell"
      "say-tell"
      "short"
      "en"
      "*She **told me** that she was ill. She **said** that she was ill.* After *tell* we name the person at once: *told **me**, told **them***. After *say* there is no person. If we need one, we add *to*: *He said goodbye **to me**.* Remember three phrases: *tell a story, tell the truth, tell a joke*."
      ["He told me his name.", "What did she say?"]
      {},
    expl
      "en.gram.reported.say-tell"
      "say-tell"
      "short"
      "ru"
      "*She **told me** that she was ill. She **said** that she was ill.* После *tell* сразу называем человека: *told **me**, told **them***. После *say* человека нет. Если он нужен, добавляем *to*: *He said goodbye **to me**.* Запомните три сочетания: *tell a story, tell the truth, tell a joke*."
      ["He told me his name.", "What did she say?"]
      { l1_contrast = "«Он сказал мне» — *he told **me***, а не *he said me*. «Сказать» с человеком — это *tell*." },
    expl
      "en.gram.reported.say-tell"
      "say-tell"
      "short"
      "uz"
      "*She **told me** that she was ill. She **said** that she was ill.* *Tell* dan keyin darrov odamni aytamiz: *told **me**, told **them***. *Say* dan keyin odam kelmaydi. Kerak boʻlsa, *to* qoʻshamiz: *He said goodbye **to me**.* Uchta birikmani eslab qoling: *tell a story, tell the truth, tell a joke*."
      ["He told me his name.", "What did she say?"]
      { l1_contrast = "*Menga aytdi* — *told me*, *aytdi* — *said*. Oʻzbekchada ikkalasi ham *aytmoq*, inglizchada odam bor-yoʻqligiga qarang." },
    expl
      "en.gram.reported.say-tell"
      "say-tell"
      "why"
      "en"
      "*Say* is about words: it can carry any sound, even one that nobody hears. *He said «hello». She said nothing.* *Tell* is about giving information, and you give it to somebody, as with *give me* and *show me*. That is why the person is part of the verb. *Tell* can also give an order: *She **told him to stop**. She **told him not to run**.* For a request we take *ask*: *She **asked him to help**.* *Say* can't do this with a person: *She said him to stop* is wrong for two reasons at once."
      []
      {},
    expl
      "en.gram.reported.say-tell"
      "say-tell"
      "why"
      "ru"
      "*Say* — о словах: оно передаёт любой звук, даже тот, которого никто не слышит. *He said «hello». She said nothing.* *Tell* — о передаче сведений, а их всегда передают кому-то, как в *give me* и *show me*. Поэтому человек — часть этого глагола. *Tell* умеет и приказывать: *She **told him to stop**. She **told him not to run**.* Для просьбы берём *ask*: *She **asked him to help**.* *Say* с человеком так не умеет: *She said him to stop* неверно сразу по двум причинам."
      []
      {},
    expl
      "en.gram.reported.say-tell"
      "say-tell"
      "why"
      "uz"
      "*Say* soʻzlar haqida: u har qanday tovushni, hatto hech kim eshitmaganini ham yetkazadi. *He said «hello». She said nothing.* *Tell* maʼlumot berish haqida, maʼlumot esa kimgadir beriladi, *give me* va *show me* dagidek. Shuning uchun odam bu feʼlning bir qismi. *Tell* buyura oladi ham: *She **told him to stop**. She **told him not to run**.* Iltimos uchun *ask* olamiz: *She **asked him to help**.* *Say* odam bilan bunday qila olmaydi: *She said him to stop* birdaniga ikki sababga koʻra notoʻgʻri."
      []
      {},
    # do you know where it is?
    expl
      "en.gram.reported.indirect-questions"
      "indirect-questions"
      "short"
      "en"
      "*Where **is the station**? Do you know where **the station is**?* When a question sits inside another sentence, it isn't a question any more. The order is as in a statement, and *do, does, did* go away: *Where **does she live**? — I don't know where **she lives**.* If there is no question word, we add *if*: *Do you know **if** she's at home?*"
      ["Do you know where my glasses are?", "He asked if I was hungry."]
      {},
    expl
      "en.gram.reported.indirect-questions"
      "indirect-questions"
      "short"
      "ru"
      "*Where **is the station**? Do you know where **the station is**?* Когда вопрос стоит внутри другой фразы, он перестаёт быть вопросом. Порядок слов — как в утверждении, а *do, does, did* уходят: *Where **does she live**? — I don't know where **she lives**.* Если вопросительного слова нет, добавляем *if*: *Do you know **if** she's at home?*"
      ["Do you know where my glasses are?", "He asked if I was hungry."]
      { l1_contrast = "«Не знаю, дома ли он» — *I don't know **if** he's at home*. Русское «ли» — это *if*. А порядок слов как в русском: «знаешь, где он живёт» — *where he lives*." },
    expl
      "en.gram.reported.indirect-questions"
      "indirect-questions"
      "short"
      "uz"
      "*Where **is the station**? Do you know where **the station is**?* Savol boshqa gap ichida turganda endi savol emas. Soʻz tartibi darak gapdagidek, *do, does, did* esa yoʻqoladi: *Where **does she live**? — I don't know where **she lives**.* Soʻroq soʻz boʻlmasa, *if* qoʻshamiz: *Do you know **if** she's at home?*"
      ["Do you know where my glasses are?", "He asked if I was hungry."]
      { l1_contrast = "*Qayerda yashashini bilmayman*: oʻzbekchada savol *-ish* bilan boʻlakka aylanadi. Inglizchada u boʻlak boʻlib qoladi, lekin tartibi darak gapdagidek: *where he lives*. *-mi* ning oʻrnida *if*." },
    expl
      "en.gram.reported.indirect-questions"
      "indirect-questions"
      "why"
      "en"
      "Turning the order round is a signal: «answer me». One signal for one sentence is enough. In *Do you know where the station is?* the signal has already been given by *Do you know*, so the second half stays calm. In *I don't know where he lives* nobody asks anything at all. The long form is also more polite. *Where's the bank?* is fine for a friend. *Could you tell me **where the bank is**?* is better for a stranger in the street. When we tell about a question later, the verb steps back too: *She asked me where I **lived**.*"
      []
      {},
    expl
      "en.gram.reported.indirect-questions"
      "indirect-questions"
      "why"
      "ru"
      "Перевёрнутый порядок — это сигнал: «ответь мне». На одну фразу хватает одного сигнала. В *Do you know where the station is?* его уже подало *Do you know*, и вторая половина спокойна. А в *I don't know where he lives* никто ни о чём и не спрашивает. К тому же длинная форма вежливее. *Where's the bank?* — для друга. *Could you tell me **where the bank is**?* — для незнакомого на улице. Если о вопросе рассказывают позже, глагол ещё и делает шаг назад: *She asked me where I **lived**.*"
      []
      {},
    expl
      "en.gram.reported.indirect-questions"
      "indirect-questions"
      "why"
      "uz"
      "Teskari tartib — bu signal: «menga javob ber». Bitta gapga bitta signal yetadi. *Do you know where the station is?* da signalni *Do you know* bergan, ikkinchi yarmi tinch qoladi. *I don't know where he lives* da esa hech kim hech narsa soʻramayapti. Uzun shakl muloyimroq ham. *Where's the bank?* — doʻst uchun. *Could you tell me **where the bank is**?* — koʻchadagi notanish odam uchun. Savol haqida keyinroq aytilsa, feʼl bir qadam orqaga ham chekinadi: *She asked me where I **lived**.*"
      []
      {},
  ],
} | s.File
