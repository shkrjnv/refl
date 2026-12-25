# CEFR A2 core, batch 4: explanations (docs/02, «Объяснение»).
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
    # older, more expensive
    expl
      "en.gram.comparison.comparative"
      "comparative"
      "short"
      "en"
      "*The bus is **cheaper than** a taxi. A taxi is **more expensive than** the bus.* A short word takes *-er*, a long one takes *more* in front. One of the two is enough. The second thing comes after *than*. Three words go their own way: *good – better, bad – worse, far – further*."
      ["Today is warmer than yesterday.", "This book is more interesting than that one."]
      {},
    expl
      "en.gram.comparison.comparative"
      "comparative"
      "short"
      "ru"
      "*The bus is **cheaper than** a taxi. A taxi is **more expensive than** the bus.* Короткое слово получает *-er*, перед длинным стоит *more*. Хватает чего-то одного. То, с чем сравниваем, идёт после *than*. Три слова живут по-своему: *good – better, bad – worse, far – further*."
      ["Today is warmer than yesterday.", "This book is more interesting than that one."]
      { l1_contrast = "По-русски можно без «чем»: «он старше меня». В английском *than* обязательно: *He's older than me*. И «более» с формой на *-er* не складывают." },
    expl
      "en.gram.comparison.comparative"
      "comparative"
      "short"
      "uz"
      "*The bus is **cheaper than** a taxi. A taxi is **more expensive than** the bus.* Qisqa soʻz *-er* oladi, uzun soʻz oldida *more* turadi. Bittasi yetadi. Nima bilan solishtirsak, u *than* dan keyin keladi. Uchta soʻz oʻzgacha: *good – better, bad – worse, far – further*."
      ["Today is warmer than yesterday.", "This book is more interesting than that one."]
      { l1_contrast = "Oʻzbekchada *mendan katta* deymiz, qoʻshimcha *-roq* boʻlmasa ham tushunarli. Inglizchada ikkalasi ham kerak: *-er* yoki *more*, keyin *than*: *older than me*." },
    expl
      "en.gram.comparison.comparative"
      "comparative"
      "why"
      "en"
      "English has two ways to say the same thing because it has two families of words. The old short ones, *cheap, old, big*, got an ending. The long ones, mostly from French, were too heavy for one more syllable, so *more* stands in front: *more comfortable*. *-Er* and *more* mean the same. That is why *more cheaper* says it twice. Words with two syllables stand in the middle: *easy* goes with the short ones, *easier*, *careful* with the long ones, and *clever* allows both: *cleverer, more clever*."
      []
      {},
    expl
      "en.gram.comparison.comparative"
      "comparative"
      "why"
      "ru"
      "Способов два, потому что в английском две семьи слов. Старые короткие слова, *cheap, old, big*, получили окончание. Длинные, чаще французские, ещё один слог не вынесли, и перед ними встало *more*: *more comfortable*. *-Er* и *more* значат одно и то же. Поэтому *more cheaper* говорит это дважды, как «более дешевле». Слова из двух слогов стоят посередине: *easy* идёт за короткими, *easier*, *careful* — за длинными, а *clever* допускает оба варианта: *cleverer, more clever*."
      []
      {},
    expl
      "en.gram.comparison.comparative"
      "comparative"
      "why"
      "uz"
      "Usul ikkita, chunki inglizchada soʻzlarning ikki oilasi bor. Eski qisqa soʻzlar, *cheap, old, big*, qoʻshimcha olgan. Uzunlari, koʻpincha fransuzchadan kelganlari, yana bir boʻgʻinni koʻtarmagan va oldiga *more* qoʻyilgan: *more comfortable*. *-Er* va *more* bir xil maʼnoda. Shuning uchun *more cheaper* buni ikki marta aytadi. Ikki boʻgʻinli soʻzlar oʻrtada: *easy* qisqalar bilan, *easier*, *careful* uzunlar bilan, *clever* esa ikkalasini ham oladi: *cleverer, more clever*."
      []
      {},
    # the oldest, the most expensive
    expl
      "en.gram.comparison.superlative"
      "superlative"
      "short"
      "en"
      "*Lola is **the tallest** girl in the class. This is **the most expensive** phone in the shop.* One stands above all the others. Short words take *-est*, long ones take *most*. *The* comes first, because there is only one like that. *Good – the best, bad – the worst*."
      ["It's the oldest house in the street.", "What is the most difficult word in this text?"]
      {},
    expl
      "en.gram.comparison.superlative"
      "superlative"
      "short"
      "ru"
      "*Lola is **the tallest** girl in the class. This is **the most expensive** phone in the shop.* Один стоит выше всех. Короткие слова получают *-est*, перед длинными стоит *most*. Впереди *the*, потому что такой только один. *Good – the best, bad – the worst*."
      ["It's the oldest house in the street.", "What is the most difficult word in this text?"]
      { l1_contrast = "Русское «самый» — это сразу и *the*, и *most*: «самый дорогой» — *the most expensive*. А «самый старый» — *the oldest*, без *most*. И «в мире» — *in the world*." },
    expl
      "en.gram.comparison.superlative"
      "superlative"
      "short"
      "uz"
      "*Lola is **the tallest** girl in the class. This is **the most expensive** phone in the shop.* Bittasi hammasidan ustun. Qisqa soʻzlar *-est* oladi, uzunlari oldida *most* turadi. Boshida *the*, chunki undayi bitta. *Good – the best, bad – the worst*."
      ["It's the oldest house in the street.", "What is the most difficult word in this text?"]
      { l1_contrast = "Oʻzbekcha *eng* hamma soʻzga bir xil qoʻshiladi: *eng katta, eng qimmat*. Inglizchada *katta* uchun *the biggest*, *qimmat* uchun *the most expensive*." },
    expl
      "en.gram.comparison.superlative"
      "superlative"
      "why"
      "en"
      "*Older* needs two: this house and that house. *The oldest* needs a group: the whole street. So with a comparative we name the other one, *older **than** ours*, and with a superlative we name the group: *the oldest **in** the street, the best day **of** my life*. A place takes *in*, a time or a set of people takes *of*. *The* is the same *the* as in *the sun*: there is one, so the listener knows which. Without a noun people sometimes drop it: *Which one is best?*"
      []
      {},
    expl
      "en.gram.comparison.superlative"
      "superlative"
      "why"
      "ru"
      "*Older* сравнивает двоих: этот дом и тот. *The oldest* нужна группа: вся улица. Поэтому при сравнении мы называем второго, *older **than** ours*, а при превосходной степени — группу: *the oldest **in** the street, the best day **of** my life*. С местом стоит *in*, со временем или кругом людей — *of*. А *the* здесь то же, что в *the sun*: такой один, и слушатель знает, какой. Без существительного его иногда опускают: *Which one is best?*"
      []
      {},
    expl
      "en.gram.comparison.superlative"
      "superlative"
      "why"
      "uz"
      "*Older* ikkitasini solishtiradi: bu uy va u uy. *The oldest* ga guruh kerak: butun koʻcha. Shuning uchun qiyosda ikkinchisini aytamiz, *older **than** ours*, orttirmada esa guruhni: *the oldest **in** the street, the best day **of** my life*. Joy bilan *in*, vaqt yoki odamlar davrasi bilan *of* keladi. *The* esa *the sun* dagi bilan bir xil: undayi bitta, tinglovchi qaysiligini biladi. Otsiz uni baʼzan tushirib qoldirishadi: *Which one is best?*"
      []
      {},
    # as tall as
    expl
      "en.gram.comparison.as-as"
      "as-as"
      "short"
      "en"
      "*I'm **as tall as** my father.* We are the same height. The word between the two *as* doesn't change: no *-er*, no *more*. With *not* it means *less*: *The film is**n't as good as** the book*, so the book is better."
      ["I'm as tall as my father.", "The film isn't as good as the book."]
      {},
    expl
      "en.gram.comparison.as-as"
      "as-as"
      "short"
      "ru"
      "*I'm **as tall as** my father.* Мы одного роста. Слово между двумя *as* не меняется: ни *-er*, ни *more*. С *not* получается «меньше»: *The film is**n't as good as** the book*, значит, книга лучше."
      ["I'm as tall as my father.", "The film isn't as good as the book."]
      { l1_contrast = "По-русски «такой же высокий, как» — два разных слова, в английском оба раза *as*. «Не такой хороший, как» — *not as good as*." },
    expl
      "en.gram.comparison.as-as"
      "as-as"
      "short"
      "uz"
      "*I'm **as tall as** my father.* Boʻyimiz teng. Ikki *as* orasidagi soʻz oʻzgarmaydi: *-er* ham, *more* ham yoʻq. *Not* bilan *kamroq* maʼnosi chiqadi: *The film is**n't as good as** the book*, demak, kitob yaxshiroq."
      ["I'm as tall as my father.", "The film isn't as good as the book."]
      { l1_contrast = "Oʻzbekchada *otamdek baland* deymiz, bitta *-dek* yetadi. Inglizchada *as* ikki marta aytiladi: *as tall as my father*." },
    expl
      "en.gram.comparison.as-as"
      "as-as"
      "why"
      "en"
      "The two *as* are like the two sides of a scale: here is my height, there is my father's, and they are level. Nothing is higher, so there is no reason for *-er*. *Than* belongs to the other picture, where one side goes up: *taller **than***. That is why the two can't be mixed: *as tall than* starts with one picture and ends with the other. *Not as good as* is also the polite way to say *worse*: *My cooking is**n't as good as** yours* hurts nobody."
      []
      {},
    expl
      "en.gram.comparison.as-as"
      "as-as"
      "why"
      "ru"
      "Два *as* — как две чаши весов: здесь мой рост, там рост отца, и чаши стоят ровно. Никто не выше, поэтому и *-er* ни к чему. *Than* — из другой картинки, где одна чаша поднялась: *taller **than***. Поэтому их нельзя смешать: *as tall than* начинает одной картинкой, а кончает другой. А ещё *not as good as* — вежливый способ сказать «хуже»: *My cooking is**n't as good as** yours* никого не обидит."
      []
      {},
    expl
      "en.gram.comparison.as-as"
      "as-as"
      "why"
      "uz"
      "Ikki *as* — tarozining ikki pallasi: bu yerda mening boʻyim, u yerda otamniki, pallalar teng. Hech kim baland emas, demak, *-er* ham kerak emas. *Than* esa boshqa rasmdan, unda bir palla koʻtarilgan: *taller **than***. Shuning uchun ularni aralashtirib boʻlmaydi: *as tall than* bir rasm bilan boshlanib, boshqasi bilan tugaydi. Yana *not as good as* — *yomonroq* deyishning muloyim yoʻli: *My cooking is**n't as good as** yours* hech kimni xafa qilmaydi."
      []
      {},
    # much bigger, very big
    expl
      "en.gram.comparison.much-bigger"
      "much-bigger"
      "short"
      "en"
      "*This bag is **very heavy**. That bag is **much heavier**.* *Very* goes with the plain word, *much* with the compared one. *A lot* and *far* work like *much*. For a small difference: ***a bit** heavier, **a little** heavier*."
      ["Our new flat is much bigger.", "Can we leave a bit earlier?"]
      {},
    expl
      "en.gram.comparison.much-bigger"
      "much-bigger"
      "short"
      "ru"
      "*This bag is **very heavy**. That bag is **much heavier**.* *Very* стоит с простой формой, *much* — со сравнительной. *A lot* и *far* работают как *much*. Если разница маленькая: ***a bit** heavier, **a little** heavier*."
      ["Our new flat is much bigger.", "Can we leave a bit earlier?"]
      { l1_contrast = "По-русски «очень большой», но «гораздо больше», и «очень больше» никто не скажет. В английском пара такая же: *very big*, *much bigger*." },
    expl
      "en.gram.comparison.much-bigger"
      "much-bigger"
      "short"
      "uz"
      "*This bag is **very heavy**. That bag is **much heavier**.* *Very* oddiy shakl bilan, *much* qiyosiy shakl bilan keladi. *A lot* va *far* ham *much* kabi. Farq kichik boʻlsa: ***a bit** heavier, **a little** heavier*."
      ["Our new flat is much bigger.", "Can we leave a bit earlier?"]
      { l1_contrast = "Oʻzbekchada *juda katta*, lekin *ancha kattaroq*. Inglizchada xuddi shunday: *very big*, *much bigger*." },
    expl
      "en.gram.comparison.much-bigger"
      "much-bigger"
      "why"
      "en"
      "*Very* turns the volume up: *hot, very hot*. *Much* measures a distance: *how much hotter?* A comparative always has a distance in it, from yesterday to today, from my bag to yours, so it needs a word of measure: *much, a lot, a bit*, or even a number: *five degrees hotter*. A plain adjective has no distance, only strength, so it takes *very*. Try the question *How much …?* *How much hotter?* makes sense, so *much hotter*. *How much hot?* doesn't, so *very hot*."
      []
      {},
    expl
      "en.gram.comparison.much-bigger"
      "much-bigger"
      "why"
      "ru"
      "*Very* прибавляет громкость: *hot, very hot*. *Much* измеряет расстояние: *how much hotter?* В сравнении расстояние есть всегда, от вчера до сегодня, от моей сумки до вашей, и ему нужно слово меры: *much, a lot, a bit* или даже число: *five degrees hotter*. В простом прилагательном расстояния нет, есть только сила, и ему подходит *very*. Проверьте вопросом «на сколько?». «На сколько жарче?» — вопрос понятный, значит, *much hotter*. «На сколько жаркий?» — нет, значит, *very hot*."
      []
      {},
    expl
      "en.gram.comparison.much-bigger"
      "much-bigger"
      "why"
      "uz"
      "*Very* ovozni balandlatadi: *hot, very hot*. *Much* masofani oʻlchaydi: *how much hotter?* Qiyosda masofa doim bor, kechadan bugungacha, mening sumkamdan siznikigacha, unga oʻlchov soʻzi kerak: *much, a lot, a bit* yoki hatto son: *five degrees hotter*. Oddiy sifatda masofa yoʻq, faqat kuch bor, unga *very* mos. *Qancha?* savoli bilan tekshiring. *Qancha issiqroq?* tushunarli, demak, *much hotter*. *Qancha issiq?* esa boshqa narsa, demak, *very hot*."
      []
      {},
    # a few, a little, few, little
    expl
      "en.gram.quantifier.few-little"
      "few-little"
      "short"
      "en"
      "*I have **a few** friends here. I have **a little** money.* *Few* counts, *little* measures. *A* changes the meaning. *I have **a few** friends*: some, and that's good. *I have **few** friends*: almost none."
      ["We have a few minutes. Let's have some tea.", "There's little time. We must hurry."]
      {},
    expl
      "en.gram.quantifier.few-little"
      "few-little"
      "short"
      "ru"
      "*I have **a few** friends here. I have **a little** money.* *Few* — о том, что считают, *little* — о том, что не считают. *A* меняет смысл. *I have **a few** friends* — несколько есть, и это хорошо. *I have **few** friends* — мало, почти нет."
      ["We have a few minutes. Let's have some tea.", "There's little time. We must hurry."]
      { l1_contrast = "«Несколько» — *a few*, «мало» — *few*. «Немного» — *a little*, «мало» — *little*. Русское «мало» не различает, считают вещь или нет." },
    expl
      "en.gram.quantifier.few-little"
      "few-little"
      "short"
      "uz"
      "*I have **a few** friends here. I have **a little** money.* *Few* — sanaladigan, *little* — sanalmaydigan narsa haqida. *A* maʼnoni oʻzgartiradi. *I have **a few** friends* — bir nechta bor, bu yaxshi. *I have **few** friends* — kam, deyarli yoʻq."
      ["We have a few minutes. Let's have some tea.", "There's little time. We must hurry."]
      { l1_contrast = "*Bir nechta* — *a few*, *kam* — *few*. *Ozgina* — *a little*, *kam* — *little*. Oʻzbekcha *kam* narsa sanaladimi, yoʻqmi, farqlamaydi." },
    expl
      "en.gram.quantifier.few-little"
      "few-little"
      "why"
      "en"
      "The number may be the same, three friends in both cases. What changes is where you look from. *A few* looks up from zero: there is something. *Few* looks down from *many*: it is not enough. So the rest of the sentence usually tells you which one fits. *We have **a little** time, so let's have a coffee. We have **little** time, so hurry.* In conversation *few* and *little* alone sound serious. People more often say *not many* and *not much*: *There is**n't much** time*."
      []
      {},
    expl
      "en.gram.quantifier.few-little"
      "few-little"
      "why"
      "ru"
      "Число может быть одним и тем же, по три друга в обоих случаях. Меняется точка, откуда смотрят. *A few* смотрит вверх от нуля: что-то есть. *Few* смотрит вниз от *many*: этого не хватает. Поэтому выбрать обычно помогает остальная фраза. *We have **a little** time, so let's have a coffee. We have **little** time, so hurry.* В разговоре *few* и *little* без *a* звучат серьёзно. Чаще говорят *not many* и *not much*: *There is**n't much** time*."
      []
      {},
    expl
      "en.gram.quantifier.few-little"
      "few-little"
      "why"
      "uz"
      "Son bir xil boʻlishi mumkin, ikkalasida ham uchta doʻst. Qayerdan qarash oʻzgaradi. *A few* noldan yuqoriga qaraydi: nimadir bor. *Few* *many* dan pastga qaraydi: yetmaydi. Shuning uchun tanlashga gapning qolgan qismi yordam beradi. *We have **a little** time, so let's have a coffee. We have **little** time, so hurry.* Suhbatda *a* siz *few* va *little* jiddiy eshitiladi. Koʻproq *not many* va *not much* deyiladi: *There is**n't much** time*."
      []
      {},
    # too big, big enough
    expl
      "en.gram.degree.too-enough"
      "too-enough"
      "short"
      "en"
      "*This coat is **too small**. It isn't **big enough**.* *Too* means more than we need, and it stands before the word. *Enough* means as much as we need, and it stands after it. Then *to* and the verb: *too tired **to go** out*."
      ["This coat is too small for me.", "He isn't old enough to drive."]
      {},
    expl
      "en.gram.degree.too-enough"
      "too-enough"
      "short"
      "ru"
      "*This coat is **too small**. It isn't **big enough**.* *Too* — больше, чем нужно, и стоит перед словом. *Enough* — столько, сколько нужно, и стоит после него. Дальше *to* и глагол: *too tired **to go** out*."
      ["This coat is too small for me.", "He isn't old enough to drive."]
      { l1_contrast = "«Достаточно большой» — порядок обратный: *big enough*. «Слишком» — *too*, и перед прилагательным без *much*: *too expensive*." },
    expl
      "en.gram.degree.too-enough"
      "too-enough"
      "short"
      "uz"
      "*This coat is **too small**. It isn't **big enough**.* *Too* — keragidan ortiq, soʻzdan oldin turadi. *Enough* — kerakligicha, soʻzdan keyin turadi. Keyin *to* va feʼl: *too tired **to go** out*."
      ["This coat is too small for me.", "He isn't old enough to drive."]
      { l1_contrast = "*Yetarlicha katta* — tartib teskari: *big enough*. *Juda ham, haddan tashqari* — *too*, sifat oldida *much* kerak emas: *too expensive*." },
    expl
      "en.gram.degree.too-enough"
      "too-enough"
      "why"
      "en"
      "Both words compare with what we need, and that makes *too* different from *very*. *The tea is **very** hot*, and maybe I like it so. *The tea is **too** hot*: it burns my tongue. Behind *too* there is always a problem. *Enough* follows an adjective, *warm **enough***, but it stands before a noun: ***enough** money, **enough** chairs*. *Too* changes with the word as well: *too hot*, but *too **much** sugar* and *too **many** people*, because sugar and people are nouns."
      []
      {},
    expl
      "en.gram.degree.too-enough"
      "too-enough"
      "why"
      "ru"
      "Оба слова сравнивают с тем, что нужно, и этим *too* отличается от *very*. *The tea is **very** hot* — и, может быть, мне так нравится. *The tea is **too** hot* — пить нельзя. За *too* всегда стоит проблема. *Enough* идёт после прилагательного, *warm **enough***, но перед существительным: ***enough** money, **enough** chairs*. *Too* тоже смотрит на слово: *too hot*, но *too **much** sugar* и *too **many** people*, потому что сахар и люди — существительные."
      []
      {},
    expl
      "en.gram.degree.too-enough"
      "too-enough"
      "why"
      "uz"
      "Ikkala soʻz ham kerakli narsa bilan solishtiradi, *too* ning *very* dan farqi shunda. *The tea is **very** hot* — balki menga shunisi yoqar. *The tea is **too** hot* — ichib boʻlmaydi. *Too* ortida doim muammo bor. *Enough* sifatdan keyin, *warm **enough***, lekin otdan oldin turadi: ***enough** money, **enough** chairs*. *Too* ham soʻzga qaraydi: *too hot*, lekin *too **much** sugar* va *too **many** people*, chunki shakar va odamlar — ot."
      []
      {},
    # somebody, anything, nothing
    expl
      "en.gram.pronoun.indefinite"
      "indefinite"
      "short"
      "en"
      "*I said **nothing**. = I did**n't** say **anything**.* One *no* in a sentence is enough: it is either in the verb or in the word *nothing, nobody, nowhere*. In a positive sentence use *something, somebody*. The verb is singular: *Everybody **is** here*."
      ["There's somebody at the door.", "I didn't say anything. = I said nothing."]
      {},
    expl
      "en.gram.pronoun.indefinite"
      "indefinite"
      "short"
      "ru"
      "*I said **nothing**. = I did**n't** say **anything**.* Одного «нет» на фразу достаточно: оно либо при глаголе, либо в слове *nothing, nobody, nowhere*. В утверждении стоят *something, somebody*. Глагол — в единственном числе: *Everybody **is** here*."
      ["There's somebody at the door.", "I didn't say anything. = I said nothing."]
      { l1_contrast = "По-русски «нет» повторяют: «я **ни**чего **не** знаю». В английском хватает одного: *I don't know anything* или *I know nothing*." },
    expl
      "en.gram.pronoun.indefinite"
      "indefinite"
      "short"
      "uz"
      "*I said **nothing**. = I did**n't** say **anything**.* Bitta gapga bitta inkor yetadi: u yo feʼlda, yo *nothing, nobody, nowhere* soʻzida. Darak gapda *something, somebody*. Feʼl birlikda: *Everybody **is** here*."
      ["There's somebody at the door.", "I didn't say anything. = I said nothing."]
      { l1_contrast = "Oʻzbekchada inkor takrorlanadi: *hech narsa bil**may**man*. Inglizchada bittasi yetadi: *I don't know anything* yoki *I know nothing*." },
    expl
      "en.gram.pronoun.indefinite"
      "indefinite"
      "why"
      "en"
      "The three beginnings are three answers to one question: is there anybody? *Some-* says yes: *There's **somebody** in the garden*. *No-* says no: *There's **nobody***. *Any-* doesn't know, so it lives in questions and after *not*, where another word has already answered. That is why *I didn't see nobody* says no twice, and in standard English two of them don't make a stronger one. *Everybody* means many people, but looks at them one by one, like *every student*: *Everybody **knows***."
      []
      {},
    expl
      "en.gram.pronoun.indefinite"
      "indefinite"
      "why"
      "ru"
      "Три начала — это три ответа на один вопрос: есть ли кто-нибудь? *Some-* говорит «да»: *There's **somebody** in the garden*. *No-* говорит «нет»: *There's **nobody***. *Any-* не знает, поэтому живёт в вопросах и после *not*, где ответ уже дало другое слово. Вот почему *I didn't see nobody* говорит «нет» дважды, а в литературном английском два «нет» друг друга не усиливают. *Everybody* — людей много, но смотрят на них по одному, как в *every student*: *Everybody **knows***."
      []
      {},
    expl
      "en.gram.pronoun.indefinite"
      "indefinite"
      "why"
      "uz"
      "Uchta boshlanish — bitta savolga uchta javob: kimdir bormi? *Some-* *ha* deydi: *There's **somebody** in the garden*. *No-* *yoʻq* deydi: *There's **nobody***. *Any-* bilmaydi, shuning uchun savolda va *not* dan keyin yashaydi, u yerda javobni boshqa soʻz bergan. Shu sababli *I didn't see nobody* ikki marta *yoʻq* deydi, adabiy inglizchada esa ikki inkor bir-birini kuchaytirmaydi. *Everybody* — odam koʻp, lekin ularga bittalab qaraladi, *every student* kabi: *Everybody **knows***."
      []
      {},
    # quick or quickly, good or well
    expl
      "en.gram.adverb.manner"
      "manner"
      "short"
      "en"
      "*She is a **careful** driver. She drives **carefully**.* *Careful* is about the person, *carefully* is about how she drives. Most of these words are made with *-ly*. *Good* becomes *well*. *Hard* and *fast* don't change: *He works **hard***."
      ["She's a careful driver. She drives carefully.", "He plays the guitar very well."]
      {},
    expl
      "en.gram.adverb.manner"
      "manner"
      "short"
      "ru"
      "*She is a **careful** driver. She drives **carefully**.* *Careful* — о человеке, *carefully* — о том, как она водит. Чаще всего прибавляется *-ly*. *Good* превращается в *well*. *Hard* и *fast* не меняются: *He works **hard***."
      ["She's a careful driver. She drives carefully.", "He plays the guitar very well."]
      { l1_contrast = "В русском та же пара: «осторожный водитель» и «водит осторожно». Но «я хорошо говорю по-английски» меняет порядок: *I speak English well*." },
    expl
      "en.gram.adverb.manner"
      "manner"
      "short"
      "uz"
      "*She is a **careful** driver. She drives **carefully**.* *Careful* — odam haqida, *carefully* — qanday haydashi haqida. Koʻpincha *-ly* qoʻshiladi. *Good* oʻrnida *well* keladi. *Hard* va *fast* oʻzgarmaydi: *He works **hard***."
      ["She's a careful driver. She drives carefully.", "He plays the guitar very well."]
      { l1_contrast = "Oʻzbekchada bitta soʻz ikkalasiga yetadi: *yaxshi bola* va *yaxshi oʻqiydi*. Inglizchada ular ikki xil: *a good boy*, lekin *he reads well*." },
    expl
      "en.gram.adverb.manner"
      "manner"
      "why"
      "en"
      "Ask what the word belongs to. *A **quick** answer*: the answer is quick. *She answered **quickly***: the answering was. *-Ly* is a label that says *I belong to the verb*. *Hard* and *fast* never got the label, and *hardly* is a different word altogether: *He works hard* means a lot, *He **hardly** works* means almost not at all. Mind the place too. An English verb doesn't like to be separated from its object, so *well* goes to the end: *You speak English **very well***."
      []
      {},
    expl
      "en.gram.adverb.manner"
      "manner"
      "why"
      "ru"
      "Спросите, к чему слово относится. *A **quick** answer* — быстрый сам ответ. *She answered **quickly*** — быстро ответила. *-Ly* — это ярлык «я при глаголе». *Hard* и *fast* ярлыка не получили, а *hardly* — вообще другое слово: *He works hard* — много работает, *He **hardly** works* — почти не работает. Следите и за местом. Английский глагол не любит, когда его отрывают от дополнения, поэтому *well* уходит в конец: *You speak English **very well***."
      []
      {},
    expl
      "en.gram.adverb.manner"
      "manner"
      "why"
      "uz"
      "Soʻz nimaga tegishli ekanini soʻrang. *A **quick** answer* — javobning oʻzi tez. *She answered **quickly*** — tez javob berdi. *-Ly* — *men feʼlga tegishliman* degan yorliq. *Hard* va *fast* bu yorliqni olmagan, *hardly* esa butunlay boshqa soʻz: *He works hard* — koʻp ishlaydi, *He **hardly** works* — deyarli ishlamaydi. Joyiga ham qarang. Ingliz feʼli toʻldiruvchidan ajralishni yoqtirmaydi, shuning uchun *well* oxiriga ketadi: *You speak English **very well***."
      []
      {},
  ],
} | s.File
