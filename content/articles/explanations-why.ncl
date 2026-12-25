# Topic «Articles»: why each rule works the way it does (docs/02, «Объяснение»).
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
        "en.gram.article.a-an-sound"
        "expl.article.a-an-sound"
        {
          en = "Two vowels in a row are hard to say: in *a apple* the voice has to stop. *N* builds a bridge between them: *an apple*. In fact *an* is the older form. It comes from *one*, and it lost its *n* where the bridge wasn't needed. So the choice depends on the very next word, even if it isn't the noun: ***an** apple*, but ***a** green apple*; ***a** day*, but ***an** easy day*. Letters are read by their names: ***an** SMS* begins with the sound /e/.",
          ru = "Две гласные подряд произносить неудобно: в *a apple* голосу приходится остановиться. *N* строит между ними мостик: *an apple*. На самом деле *an* старше. Оно произошло от *one* и потеряло *n* там, где мостик не нужен. Поэтому выбор зависит от ближайшего слова, даже если это не существительное: ***an** apple*, но ***a** green apple*; ***a** day*, но ***an** easy day*. Сокращения читают по названиям букв: ***an** SMS* начинается со звука /e/.",
          uz = "Ketma-ket ikki unlini aytish noqulay: *a apple* da ovoz toʻxtab qoladi. *N* ular orasiga koʻprik quradi: *an apple*. Aslida *an* eskiroq. U *one* dan kelib chiqqan va koʻprik kerak boʻlmagan joyda *n* ni yoʻqotgan. Shuning uchun tanlov eng yaqin soʻzga bogʻliq, u ot boʻlmasa ham: ***an** apple*, lekin ***a** green apple*; ***a** day*, lekin ***an** easy day*. Qisqartmalar harf nomi bilan oʻqiladi: ***an** SMS* /e/ tovushidan boshlanadi.",
        },
      why
        "en.gram.article.first-mention"
        "expl.article.first-mention"
        {
          en = "*A* comes from *one*: one of many. The listener can't tell which one, and that is fine. *I need **a** doctor*: any doctor will do. *I need **the** doctor*: we both know her, and she is late. For the same reason jobs take *a*: *She's **a** teacher*, one of all the teachers. *A* means one thing, so it can't stand with several or with things we don't count: ***some** books, **some** water*.",
          ru = "*A* произошло от *one*: один из многих. Какой именно, слушатель не знает, и это нормально. *I need **a** doctor* — подойдёт любой врач. *I need **the** doctor* — тот, которого мы оба знаем. Поэтому и с профессиями говорят *a*: *She's **a** teacher*, одна из всех учителей. *A* — это одна вещь, так что с несколькими и с тем, что не считают, оно не встанет: ***some** books, **some** water*. Помогает проверка: если можно сказать «какой-то», «один», нужно *a*.",
          uz = "*A* *one* soʻzidan kelib chiqqan: koʻpdan bittasi, oʻzbekcha *bir* kabi: *bir kishi keldi*. Aynan qaysi biri, tinglovchi bilmaydi, bu tabiiy. *I need **a** doctor* — istalgan shifokor boʻladi. *I need **the** doctor* — ikkimiz ham biladigan shifokor. Kasb bilan ham *a* keladi: *She's **a** teacher*. Oʻzbekchada bu yerda *bir* aytilmaydi, inglizchada *a* kerak. *A* bitta narsa degani, shuning uchun koʻplik va sanalmaydigan narsalar bilan kelmaydi: ***some** books, **some** water*.",
        },
      why
        "en.gram.article.second-mention"
        "expl.article.second-mention"
        {
          en = "*The* tells the listener: you know which one. There are three ways to know. It was named before: *I bought a book. **The** book is short.* There is only one here: ***the** sun, **the** kitchen, **the** boss*. Or the next words explain it: ***the** keys **on the table***. To choose, imagine the listener asking *Which one?* If the question is natural, say *a*. If the answer is already clear, say *the*. *Close **a** door* sounds strange in a room with one door.",
          ru = "*The* говорит слушателю: вы знаете, какой. Узнать можно тремя путями. Вещь уже назвали: *I bought a book. **The** book is short.* Она здесь одна: ***the** sun, **the** kitchen, **the** boss*. Или её объясняют следующие слова: ***the** keys **on the table***. Чтобы выбрать, представьте, что слушатель спросит: «Какой?» Если вопрос уместен, говорите *a*. Если ответ и так ясен — *the*. *Close **a** door* звучит странно в комнате, где дверь одна.",
          uz = "*The* tinglovchiga aytadi: siz qaysiligini bilasiz. Bilishning uchta yoʻli bor. Narsa oldin aytilgan: *I bought a book. **The** book is short.* U shu yerda bitta: ***the** sun, **the** kitchen, **the** boss*. Yoki uni keyingi soʻzlar tushuntiradi: ***the** keys **on the table***. Oʻzbekchada buni koʻpincha *-ni* koʻrsatadi: *kitob oʻqidim* va *kitob**ni** oʻqidim*. Tanlash uchun tinglovchi *Qaysi?* deb soʻrashini tasavvur qiling. Savol oʻrinli boʻlsa, *a*. Javob aniq boʻlsa, *the*.",
        },
      why
        "en.gram.article.zero-general"
        "expl.article.zero-general"
        {
          en = "*The* draws a line around something: these ones, not the others. When we mean the whole kind, there is no line to draw, so there is no article. *I like **music***: all music. ***The music** is too loud*: what is playing here. *Children need sleep*: all children. ***The children** are asleep*: ours. But one thing that you can count never stands alone. *Cat is clever* is not a sentence in English. Say ***Cats** are clever* or ***A cat** is a clever animal*.",
          ru = "*The* обводит вещь линией: именно эти, не другие. Когда речь обо всём роде, обводить нечего, и артикля нет. *I like **music*** — музыка вообще. ***The music** is too loud* — та, что играет здесь. *Children need sleep* — все дети. ***The children** are asleep* — наши. Но одна вещь, которую можно посчитать, в одиночку не стоит никогда. *Cat is clever* по-английски не говорят. Скажите ***Cats** are clever* или ***A cat** is a clever animal*.",
          uz = "*The* narsaning atrofiga chiziq tortadi: aynan shular, boshqalari emas. Butun tur haqida gapirsak, chiziq kerak emas, artikl ham yoʻq. *I like **music*** — umuman musiqa. ***The music** is too loud* — shu yerda chalinayotgani. *Children need sleep* — hamma bolalar. ***The children** are asleep* — bizniki. Oʻzbekchada *Mushuk aqlli* desa boʻladi. Inglizchada sanaladigan bitta narsa yolgʻiz turmaydi: ***Cats** are clever* yoki ***A cat** is a clever animal*.",
        },
      why
        "en.gram.noun.countability"
        "expl.noun.countability"
        {
          en = "The question is how English sees the thing: as pieces or as one mass. *Bread, rice, money, furniture, news, advice, information* are a mass, even if you can point at the pieces. To count a mass, take a unit: *a **glass** of water, two **pieces** of advice, three **slices** of bread*. Some words live on both sides. *I drink **coffee***: the drink. *Two **coffees**, please*: two cups. So don't ask only what the word is, ask what you mean by it.",
          ru = "Вопрос в том, как английский видит вещь: по штукам или сплошной массой. *Bread, rice, money, furniture, news, advice, information* — масса, даже если на отдельные части можно показать пальцем. Чтобы посчитать массу, берут единицу: *a **glass** of water, two **pieces** of advice, three **slices** of bread*, как «два куска хлеба». Некоторые слова бывают и тем и другим. *I drink **coffee*** — напиток. *Two **coffees**, please* — две чашки. Поэтому смотрите не только на слово, но и на то, что вы имеете в виду.",
          uz = "Gap ingliz tili narsani qanday koʻrishida: donalab yoki yaxlit. *Bread, rice, money, furniture, news, advice, information* — yaxlit, garchi boʻlaklarini barmoq bilan koʻrsatsa boʻlsa ham. Ularni sanash uchun oʻlchov olinadi: *a **glass** of water, two **pieces** of advice, three **slices** of bread*, oʻzbekcha *ikki **boʻlak** non* kabi. Baʼzi soʻzlar ikki xil boʻladi. *I drink **coffee*** — ichimlik. *Two **coffees**, please* — ikki finjon. Shuning uchun faqat soʻzga emas, nimani nazarda tutayotganingizga ham qarang.",
        },
    ],
} | s.File
