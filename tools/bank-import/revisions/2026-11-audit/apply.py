# Fixes from the independent audit of 2026-11-29 (work/audit/findings-*.jsonl).
import json, re, sys
sys.path.insert(0, "/home/claude/work")
from bankids import bank

ROOT = "/home/claude/refl/content/"
ids, files = bank()
M = lambda s: None if s is None else "en.mis." + s

def T(i):
    return ids[i][3]

def hint(i, en, ru, uz):
    T(i)["hint"] = {"en": en, "ru": ru, "uz": uz}

def why(i, en, ru, uz):
    T(i)["why"] = {"en": en, "ru": ru, "uz": uz}

def sub_all(i, old, new, fields=("stimulus", "why", "hint")):
    k = T(i); n = 0
    for f in fields:
        if f == "stimulus":
            if old in k["stimulus"]:
                k["stimulus"] = k["stimulus"].replace(old, new); n += 1
        else:
            for L, v in k[f].items():
                if old in v:
                    k[f][L] = v.replace(old, new); n += 1
    assert n, (i, old)

def accept(i, *more):
    k = T(i)
    for m in more:
        if m not in k["accepted"]:
            k["accepted"].append(m)

def options(i, opts):
    T(i)["options"] = [{"text": t, "misconception": M(m)} for t, m in opts]

# ---------------------------------------------------------------- bank ----
# "These buses is plural" reads as bad grammar: "The words *these buses* are plural".
PL = re.compile(r"(^|: |\. |Because )((?!Because )[A-Za-z][A-Za-z' ]*?) is plural")
def plural_fix(text):
    def r(m):
        lead, phrase = m.group(1), m.group(2)
        if "subject" in phrase or "phrase" in phrase:
            return m.group(0)
        words = phrase.split()
        quoted = "*" + phrase[0].lower() + phrase[1:] + "*"
        head = ("The word " + quoted + " is plural") if len(words) == 1 else ("The words " + quoted + " are plural")
        if lead in (": ", "Because "):
            head = head[0].lower() + head[1:]
        return lead + head
    return PL.sub(r, text)
for i, (f, ti, idx, k) in ids.items():
    for fld in ("hint", "why"):
        k[fld]["en"] = plural_fix(k[fld]["en"])

hint("a1.can-ability.question.choice.1",
     "The question asks if she is able to ride a bicycle. Which word asks about ability, and does it change after she?",
     "Вопрос о том, умеет ли она кататься на велосипеде. Какое слово спрашивает об умении и меняется ли оно после she?",
     "Savol uning velosiped hayday olish-olmasligi haqida. Qaysi soʻz qobiliyat haqida soʻraydi va u *she* dan keyin oʻzgaradimi?")

# demonstratives: "put ___ boxes right here" → the boxes are elsewhere.
T("a1.demonstratives.mixed.choice.1")["stimulus"] = "___ heavy boxes right here next to my chair are full of books."
why("a1.demonstratives.mixed.choice.1",
    "More than one box, and right here means near: These heavy boxes right here next to my chair are full of books.",
    "Коробок несколько, и right here значит рядом: *These heavy boxes right here next to my chair are full of books.*",
    "Qutilar bir nechta, *right here* esa yaqinda degani: *These heavy boxes right here next to my chair are full of books.*")

# imperative
sub_all("a1.imperative.affirmative.choice.2", "on page ten", "at page ten")
sub_all("a1.imperative.negative.gap.2", "because it is rainy", "— it is raining")
T("a1.imperative.with-be.gap.1")["why"]["uz"] = "Sifat bilan keladigan buyruq gap feʼlning asosiy shakli *Be* bilan boshlanadi: *Be quiet in the library, please.*"
T("a1.imperative.affirmative.choice.1")["why"]["uz"] = "Iltimos maʼnosidagi gap *you* va *to*siz, feʼlning asosiy shakli *Close* bilan boshlanadi: *Close the door, please — it is cold in the room.*"

# plural
hint("a1.plural-irregular.body-animals.choice.1",
     "Tooth has an irregular plural: you do not add -s or -es.",
     "У tooth неправильное множественное число: -s или -es не добавляются.",
     "*tooth* koʻplikda istisno shaklga ega: *-s* yoki *-es* qoʻshilmaydi.")
hint("a1.plural-irregular.body-animals.choice.2",
     "The verb are needs a plural noun. Foot has an irregular plural: you do not add -s.",
     "Глаголу are нужно существительное во множественном числе. У foot неправильное множественное число: -s не добавляется.",
     "*are* feʼli koʻplikdagi otni talab qiladi. *foot* koʻplikda istisno shaklga ega: *-s* qoʻshilmaydi.")
sub_all("a1.plural-regular.mixed.gap.1", "at every lesson", "in every lesson")
hint("a1.plural-regular.sibilant-es.gap.1",
     "A shop sells many of them, so use the plural. Watch ends in -ch.",
     "Магазин продаёт много таких вещей, поэтому нужно множественное число. Watch оканчивается на -ch.",
     "Doʻkon bunday narsalardan koʻp sotadi, shuning uchun koʻplik kerak. *watch* *-ch* bilan tugaydi.")
T("a1.plural-regular.sibilant-es.choice.2")["hint"]["uz"] = "*box* soʻzining oxirgi harfiga qarang: *-x* bilan tugagan otlarga *-s* dan oldin yana bir harf kerak."

# possessive 's, plural owners: "of" options are grammatical; make the plural
# owner explicit so the singular apostrophe is the error.
k = T("a1.possessive-s.plural-owner.choice.1")
k["stimulus"] = "I visit ___ every Sunday: Mum and Dad live near the central park."
k["answer"] = "my parents' house"
options("a1.possessive-s.plural-owner.choice.1", [
    ("my parent's house", "possessive.plural-apostrophe-position"),
    ("my parents's house", "possessive.plural-apostrophe-position"),
    ("my parent house", "possessive.missing-apostrophe")])
why("a1.possessive-s.plural-owner.choice.1",
    "Two owners, Mum and Dad: parents already ends in -s, so add only an apostrophe: I visit my parents' house every Sunday.",
    "Владельцев двое, мама и папа: *parents* уже оканчивается на -s, поэтому добавляется только апостроф: *I visit my parents' house every Sunday.*",
    "Egalar ikkita — onam va dadam: *parents* allaqachon *-s* bilan tugaydi, shuning uchun faqat apostrof qoʻyiladi: *I visit my parents' house every Sunday.*")
k = T("a1.possessive-s.plural-owner.choice.2")
k["stimulus"] = "All twenty students gave their notebooks to the teacher. Now she is checking ___."
options("a1.possessive-s.plural-owner.choice.2", [
    ("the student's notebooks", "possessive.plural-apostrophe-position"),
    ("the students's notebooks", "possessive.plural-apostrophe-position"),
    ("the student notebook's", "possessive.missing-apostrophe")])
why("a1.possessive-s.plural-owner.choice.2",
    "Twenty owners: students already ends in -s, so add only an apostrophe: Now she is checking the students' notebooks.",
    "Владельцев двадцать: *students* уже оканчивается на -s, поэтому добавляется только апостроф: *Now she is checking the students' notebooks.*",
    "Egalar yigirmata: *students* allaqachon *-s* bilan tugaydi, shuning uchun faqat apostrof qoʻyiladi: *Now she is checking the students' notebooks.*")

# prepositions
accept("a1.preposition-place.in-on.gap.1", "into")
accept("a1.preposition-place.mixed.gap.1", "onto")

# continuous: "stopping at the stop"; the simple-for-now error gets its own mistake.
k = T("a1.continuous-affirmative.pick.2")
k["stimulus"] = "Look! The red bus ___ to our stop now."
k["answer"] = "is coming"
options("a1.continuous-affirmative.pick.2", [
    ("comes", "continuous.simple-for-now"), ("coming", "present.bare-ing-without-be"),
    ("is come", "continuous.missing-ing")])
why("a1.continuous-affirmative.pick.2",
    "Look! and now show an action happening at this moment: is + coming. Look! The red bus is coming to our stop now.",
    "Look! и now показывают действие прямо сейчас: *is* + *coming*. *Look! The red bus is coming to our stop now.*",
    "*Look!* va *now* ayni paytdagi harakatni koʻrsatadi: *is* + *coming*. *Look! The red bus is coming to our stop now.*")
hint("a1.continuous-questions.word-order.1",
     "Which form of be starts a question with you, and which form does read take for an action now?",
     "Какая форма be начинает вопрос с you и какая форма read нужна для действия сейчас?",
     "*you* bilan savolni *be* ning qaysi shakli boshlaydi va hozirgi harakat uchun *read* qaysi shaklda boʻladi?")
for i, (f, ti, idx, k) in ids.items():
    if not i.startswith("a1.continuous-"):
        continue
    for o in k.get("options", []) + k.get("expected_wrong", []):
        if o.get("misconception") == "en.mis.present.simple-vs-continuous":
            o["misconception"] = "en.mis.continuous.simple-for-now"
# new mistake, owned by continuous-affirmative
data = files[ids["a1.continuous-affirmative.pick.2"][0]]
topic = data[ids["a1.continuous-affirmative.pick.2"][1]]
if not any(m["id"] == "en.mis.continuous.simple-for-now" for m in topic["new_misconceptions"]):
    topic["new_misconceptions"].append({
        "id": "en.mis.continuous.simple-for-now",
        "title": {"en": "Present simple used for an action happening now",
                  "ru": "Present Simple вместо действия, которое идёт сейчас",
                  "uz": "Hozir boʻlayotgan harakat uchun Present Simple ishlatilgan"},
        "affects": ["en.gram.present-continuous.affirmative", "en.gram.present-continuous.questions"],
        "origin": "l1-transfer", "l1": {"uz": True, "ru": True}, "prior": {"uz": 0.5, "ru": 0.5},
        "micro": {"en": "For an action happening now (*now*, *at the moment*, *Look!*), use am/is/are + -ing: *It is raining*, not *It rains*.",
                  "ru": "Для действия, которое идёт сейчас (*now*, *at the moment*, *Look!*), нужно am/is/are + -ing: *It is raining*, а не *It rains*. В русском для этого нет отдельной формы.",
                  "uz": "Hozir boʻlayotgan harakat uchun (*now*, *at the moment*, *Look!*) am/is/are + -ing ishlatiladi: *It rains* emas, *It is raining*."}})
# micro texts owned by the bank
def micro(mis_id, en, ru, uz):
    for f, data in files.items():
        for t in data:
            for m in t["new_misconceptions"]:
                if m["id"] == mis_id:
                    m["micro"] = {"en": en, "ru": ru, "uz": uz}
                    return
    raise KeyError(mis_id)
def mtitle(mis_id, **langs):
    for f, data in files.items():
        for t in data:
            for m in t["new_misconceptions"]:
                if m["id"] == mis_id:
                    m["title"].update(langs)
                    return
    raise KeyError(mis_id)
micro("en.mis.present.bare-ing-without-be",
      "A verb with -ing needs am, is or are before it: *Our teacher is speaking*, not *Our teacher speaking*. For a habit, use the simple form: *We live here*.",
      "Глаголу с -ing нужен am, is или are: *Our teacher is speaking*, а не *Our teacher speaking*. Для привычки — простая форма: *We live here*.",
      "-ing li feʼldan oldin am, is yoki are kerak: *Our teacher speaking* emas, *Our teacher is speaking*. Odatiy ish uchun oddiy shakl: *We live here*.")
micro("en.mis.be.do-support-question",
      "Before a noun, an adjective, a place or an -ing verb, a question starts with Am, Is or Are, not Do or Does: *Is she at home?*, *Is he working?*",
      "Перед существительным, прилагательным, указанием места или глаголом с -ing вопрос начинается с Am, Is или Are, а не с Do или Does: *Is she at home?*, *Is he working?*",
      "Ot, sifat, joyni bildiruvchi soʻz yoki *-ing* li feʼl bilan savol *Do* yoki *Does* bilan emas, *Am*, *Is* yoki *Are* bilan boshlanadi: *Is she at home?*, *Is he working?*")
for f, data in files.items():
    for t in data:
        for m in t["new_misconceptions"]:
            if m["id"] == "en.mis.be.do-support-negative":
                m["micro"]["ru"] = "С существительными, прилагательными и указаниями места используется *am not*, *isn't* или *aren't*, а не *don't* или *doesn't*."
                m["micro"]["uz"] = "Ot, sifat va joyni bildiruvchi soʻzlar bilan *don't* yoki *doesn't* emas, *am not*, *isn't* yoki *aren't* ishlatiladi."
mtitle("en.mis.be.wrong-person", ru="Форма be не согласована с подлежащим")
mtitle("en.mis.adjective.after-noun", ru="Прилагательное стоит после существительного, а не перед ним")
mtitle("en.mis.adverb.frequency-before-be", ru="Наречие частоты стоит перед be, а не после него")
mtitle("en.mis.plural.regular-s-on-irregular", uz="Istisno otga oddiy -s qoʻshilgan")

# present simple
NEG_YOU = lambda s: ("Which negative helper goes with %s, and what form does the main verb take after it?" % s,
                     "Какой вспомогательный глагол нужен для отрицания с %s и в какой форме стоит смысловой глагол?" % s,
                     "*%s* bilan inkor uchun qaysi yordamchi feʼl kerak va asosiy feʼl qaysi shaklda keladi?" % s)
for i, (f, ti, idx, k) in ids.items():
    if i.startswith("a1.present-negative.") and "does the main verb keep -s" in k["hint"]["en"]:
        subj = re.search(r"goes with (.+?), and", k["hint"]["en"]).group(1)
        if subj in ("You", "They"):
            hint(i, *NEG_YOU(subj))
hint("a1.present-questions.does.gap.1",
     "Look at the subject he. Is the form the same as with I and you?",
     "Посмотрите на подлежащее he. Та же ли здесь форма, что с I и you?",
     "*he* egasiga qarang. *I* va *you* bilan ishlatiladigan shakl bu yerga ham mosmi?")

# pronouns
k = T("a1.pronoun-object.after-preposition.gap.2")
why("a1.pronoun-object.after-preposition.gap.2",
    "After the preposition next to, he becomes him: I sit next to him.",
    "После предлога *next to* местоимение *he* меняется на *him*: *I sit next to him.*",
    "*next to* predlogidan keyin *he* olmoshi *him* ga oʻzgaradi: *I sit next to him.*")
hint("a1.pronoun-object.after-preposition.gap.2",
     "Use the object form of he after next to.",
     "После next to нужна объектная форма he.",
     "*next to* dan keyin *he* ning obyekt shakli kerak.")
hint("a1.pronoun-subject.sentence-start.choice.2",
     "Am needs a subject before it. Which option can be a subject?",
     "Перед am нужно подлежащее. Какой из вариантов может быть подлежащим?",
     "*am* dan oldin ega kerak. Qaysi variant ega boʻla oladi?")
T("a1.pronoun-subject.mixed.gap.1")["why"]["en"] = "A school is one place, a thing and not a person, so use it: Our school is big, and it has a football field."

# quantifiers
T("a1.much-many.negative.1")["hint"]["en"] = "Here time means time in general, not times (occasions). Can you count it in this meaning?"
sub_all("a1.much-many.how-question.choice.3", "need for this English dictionary", "need to buy this English dictionary")
k = T("a1.some-any.question.choice.1")
k["stimulus"] = "Are there ___ eggs in the fridge, or do we need to buy some?"
why("a1.some-any.question.choice.1",
    "This is an ordinary question: we don't know if there are eggs. Use any: Are there any eggs in the fridge, or do we need to buy some?",
    "Это обычный вопрос: мы не знаем, есть ли яйца. Нужно *any*: *Are there any eggs in the fridge, or do we need to buy some?*",
    "Bu oddiy savol: tuxum bor-yoʻqligini bilmaymiz. *any* kerak: *Are there any eggs in the fridge, or do we need to buy some?*")

# there is / are
for i in ("a1.there-is-are.mixed.gap.1", "a1.there-is-are.singular.gap.1"):
    accept(i, "there's")
accept("a1.there-is-are.type.1", "There's", "there's")
for i in ("a1.there-is-are.type.1", "a1.there-is-are.type.2", "a1.there-is-are.singular.gap.1", "a1.there-is-are.plural.gap.1"):
    hint(i, "Look at the noun after the gap: one thing or more than one?",
         "Посмотрите на существительное после пропуска: один предмет или несколько?",
         "Boʻsh joydan keyingi otga qarang: bitta narsami yoki bir nechtami?")

# global wording fixes, ru and uz
def each_text(fn):
    for f, data in files.items():
        for t in data:
            for k in t["tasks"]:
                for fld in ("hint", "why"):
                    for L in ("ru", "uz"):
                        k[fld][L] = fn(L, k[fld][L])
            for m in t["new_misconceptions"]:
                for L in ("ru", "uz"):
                    m["micro"][L] = fn(L, m["micro"][L]); m["title"][L] = fn(L, m["title"][L])
def wording(L, s):
    if L == "uz":
        s = re.sub(r"(\*[^*\s][^*]*\*) siz\b", r"\1siz", s)           # suffix -siz attached
        s = s.replace("qilmaslikni qanday aytiladi", "qilmaslikni qanday aytasiz")
        s = s.replace("buyruqni qanday inkor qilinadi", "buyruq qanday inkor qilinadi")
        s = s.replace("ekanini qanday koʻrsatiladi", "ekanini qanday koʻrsatasiz")
        s = s.replace("Ingliz tilida buni qanday koʻrsatiladi", "Ingliz tilida bu qanday koʻrsatiladi")
        s = s.replace("Unga biror narsa tegishli", "Ularga biror narsa tegishli")
        s = s.replace("harakat soʻzidan", "feʼldan").replace("harakat soʻzi", "feʼl")
        s = s.replace("Iltimos gap", "Iltimos maʼnosidagi gap")
    else:
        s = s.replace("Как сказать кому-то не делать что-то?", "Как попросить кого-то не делать чего-то?")
        s = s.replace("Как показать, что ему что-то принадлежит?", "Как показать, что им что-то принадлежит?")
    return s
each_text(wording)

for f, data in files.items():
    json.dump(data, open(f, "w"), ensure_ascii=False, indent=1)
print("bank sources written")

# ------------------------------------------------------------ ncl files ---
def rep(path, old, new, count=1):
    p = ROOT + path
    s = open(p).read()
    n = s.count(old)
    assert n == count, (path, old[:60], n)
    open(p, "w").write(s.replace(old, new))

# articles: a/an by sound
rep("articles/items-a-an.ncl", '''    id = "art.aan.%{fam}.%{word}",
    version = 1,''', '''    id = "art.aan.%{fam}.%{word}",
    # Version 2 of the vowel words: `the` is also right with a known thing,
    # so it is no longer an option.
    version = if sound == "vowel" then 2 else 1,''')
rep("articles/items-a-an.ncl", '''          { text = "—", misconception = b.mis.omission },
        ]
        @ (if sound == "vowel" then [{ text = "the", misconception = b.mis.the_for_new }] else []),
      hint = sound_hint,
      why = why_of sound word,''', '''          { text = "—", misconception = b.mis.omission },
        ],
      hint = sound_hint,
      why = why_of sound word,''')
rep("articles/items-a-an.ncl", '"She studies at ___ university."', '"There is ___ university in our town."')
rep("articles/items-a-an.ncl", '"Students at this school wear ___ uniform."', '"My sister has ___ uniform for her new school."')
rep("articles/items-a-an.ncl", '"My brother goes to ___ (university) in Tashkent."', '"Next to our house there is ___ (university)."')
rep("articles/items-a-an.ncl", '"We saw ___ (island) from the plane."', '"Look! There is ___ (island) in the sea."')
# countability
rep("articles/items-countability.ncl", '''  ru = "*%{noun}* не считается: без *a/an* и без *-s*, говорят *some %{noun}*.",
  en = "You can't count *%{noun}*: no *a/an*, no *-s*. Say *some %{noun}*.",''',
    '''  ru = "*%{noun}* — неисчисляемое: без *a/an* и без *-s*, говорят *%{noun}* или *some %{noun}*.",
  en = "You can't count *%{noun}*: no *a/an*, no *-s*. Say *%{noun}* or *some %{noun}*.",''')
rep("articles/items-countability.ncl", 'uz = "*%{noun}* sanalmaydi: *a/an* ham, *-s* ham qoʻshilmaydi, *some %{noun}* deyiladi.",',
    'uz = "*%{noun}* sanalmaydi: *a/an* ham, *-s* ham qoʻshilmaydi, *%{noun}* yoki *some %{noun}* deyiladi.",')
rep("articles/items-countability.ncl", 'ru = "*Advice* не считается: *some advice*, а не *an advice*.",', 'ru = "*Advice* — неисчисляемое: *some advice*, а не *an advice*.",')
rep("articles/items-countability.ncl", 'ru = "*Bread* не считается: *some bread*, а не *a bread*.",', 'ru = "*Bread* — неисчисляемое: *some bread*, а не *a bread*.",')
rep("articles/items-countability.ncl", 'choice "water" "Can I have ___, please? I\'m thirsty.",', 'choice "water" "There is ___ in the bottle.",')
rep("articles/explanations.ncl", "в английском не считаются, поэтому без *a/an*", "в английском неисчисляемые, поэтому без *a/an*")
rep("articles/explanations.ncl", "**Water**, **advice**: их не считают, поэтому", "**Water**, **advice**: это неисчисляемые, поэтому")
rep("articles/explanations.ncl", "а английские *advice* и *news* не считаются: не *advices*", "а английские *advice* и *news* неисчисляемые: не *advices*")
rep("articles/explanations.ncl", "После числа в английском всегда множественное число: *three chairs*", "После числа больше одного в английском нужно множественное число: *three chairs*")
rep("articles/misconceptions.ncl", 'ru = "Единственное число после числа",', 'ru = "Единственное число после числительного",')
# zero article
rep("articles/items-zero.ncl", '"I love ___. They are so friendly."', '"I love ___. They are my favourite animals."')
rep("articles/items-zero.ncl", '''      answer = noun,
      accepted = [noun],
      expected_wrong = [''', '''      # A gap at the start of the sentence shows its answer capitalised.
      answer = if std.string.substring 0 3 frame == "___" then capital noun else noun,
      accepted = [noun],
      expected_wrong = [''')
# first mention: nothing in "I have ___ cat." says it is new
rep("articles/items.ncl", 'stimulus = "I have ___ %{noun}.",', 'stimulus = "Guess what? I have ___ %{noun} at home.",')

# A1 core explanations and micro-explanations
E = "a1-core/explanations-mis.ncl"
rep(E, "В русском глагол в настоящем времени опускается, в английском нет.", "В русском связка «быть» в настоящем времени опускается, в английском — нет.")
rep(E, "Oʻzbekchada ham «men roziman» bitta feʼl bilan aytiladi.", "Oʻzbekchada «roziman» deymiz, lekin inglizchada *agree* feʼlining oʻzi yetarli.")
rep(E, "With he, she, it the verb takes -s: *He goes*, not *He go*. The -s is the only change in the present simple.",
    "With *he*, *she*, *it* the verb takes *-s* (or *-es*): *He works*, not *He work*; *She goes*, not *She go*.")
rep(E, "С he, she, it у глагола появляется -s: *He goes*, а не *He go*. В Present Simple это единственное изменение.",
    "С *he*, *she*, *it* у глагола появляется *-s* (или *-es*): *He works*, а не *He work*; *She goes*, а не *She go*.")
rep(E, "he, she, it bilan feʼlga -s qoʻshiladi: *He goes*, *He go* emas. Present Simple da faqat shu oʻzgaradi.",
    "*he*, *she*, *it* bilan feʼlga *-s* (yoki *-es*) qoʻshiladi: *He work* emas, *He works*; *She go* emas, *She goes*.")
rep(E, "Questions and negatives need do/does: *Does he work?*, *He doesn't work*. Without do, English has no question or negative.",
    "With action verbs in the present simple, questions and negatives need do/does: *Does he work?*, *He doesn't work*. Without do/does, these questions and negatives are wrong.")
rep(E, "В вопросах и отрицаниях нужно do/does: *Does he work?*, *He doesn't work*. Без do английский вопрос и отрицание не строит.",
    "С глаголами действия в Present Simple вопросы и отрицания строятся с do/does: *Does he work?*, *He doesn't work*. Без do/does такой вопрос или отрицание будет ошибкой.")
rep(E, "Savol va inkorlarda do/does kerak: *Does he work?*, *He doesn't work*. do boʻlmasa, inglizchada savol va inkor qurilmaydi.",
    "Present Simple zamonida harakat feʼllari bilan savol va inkor do/does yordamida tuziladi: *Does he work?*, *He doesn't work*. do/does boʻlmasa, bunday savol va inkor xato boʻladi.")
rep(E, "After a question word, put the auxiliary before the subject: *Where do you live?*, not *Where you live?*.",
    "After a question word, the helper (do/does or am/is/are) goes before the subject: *Where do you live?*, *Where is your brother?*, not *Where you live?*, *Where your brother is?*.")
rep(E, "После вопросительного слова вспомогательный глагол стоит перед подлежащим: *Where do you live?*, а не *Where you live?*.",
    "После вопросительного слова вспомогательный глагол (do/does или am/is/are) стоит перед подлежащим: *Where do you live?*, *Where is your brother?*, а не *Where you live?*, *Where your brother is?*.")
rep(E, "Savol soʻzidan keyin yordamchi feʼl egadan oldin turadi: *Where do you live?*, *Where you live?* emas.",
    "Savol soʻzidan keyin yordamchi feʼl (*do/does* yoki *am/is/are*) egadan oldin turadi: *Where do you live?*, *Where is your brother?* — *Where you live?*, *Where your brother is?* emas.")
rep(E, "Use in for months and years, on for days, at for clock times: *in July*, *on Monday*, *at seven*.",
    "Use in for months, years, seasons and parts of the day, on for days and dates, at for clock times and at night: *in July*, *in the morning*, *on Monday*, *at seven*.")
rep(E, "In — месяцы и годы, on — дни, at — время на часах: *in July*, *on Monday*, *at seven*.",
    "In — месяцы, годы, времена года и части дня, on — дни и даты, at — время на часах и *at night*: *in July*, *in the morning*, *on Monday*, *at seven*.")
rep(E, "In — oylar va yillar, on — kunlar, at — soat vaqti: *in July*, *on Monday*, *at seven*.",
    "In — oylar, yillar, fasllar va kun qismlari, on — kunlar va sanalar, at — soat vaqti va *at night*: *in July*, *in the morning*, *on Monday*, *at seven*.")
R = "a1-core/explanations-kc-reference.ncl"
rep(R, '"In July, on Monday, at seven o\'clock. Use in for months and years, on for days and dates, at for clock times."',
    '"In July, on Monday, at seven o\'clock. Use in for months, years, seasons and parts of the day (in the morning); on for days and dates; at for clock times and at night."')
rep(R, "In — месяцы и годы, on — дни и даты, at — время на часах.", "In — месяцы, годы, времена года и части дня (*in the morning*), on — дни и даты, at — время на часах и *at night*.")
rep(R, "In — oylar va yillar, on — kunlar va sanalar, at — soat vaqti uchun.", "In — oylar, yillar, fasllar va kun qismlari (*in the morning*), on — kunlar va sanalar, at — soat vaqti va *at night* uchun.")
rep(R, "Some = positive, any = negative and questions.", "Some = positive sentences, offers and requests (Would you like some tea?); any = negatives and ordinary questions.")
rep(R, "Some — в утверждениях, any — в отрицаниях и вопросах.", "Some — в утверждениях, а также в предложениях-угощениях и просьбах (*Would you like some tea?*); any — в отрицаниях и обычных вопросах.")
rep(R, "Some — tasdiq gaplarda, any — inkor va savollarda.", "Some — tasdiq gaplarda hamda taklif va iltimoslarda (*Would you like some tea?*), any — inkor gaplarda va oddiy savollarda.")
N = "a1-core/explanations-kc-nouns.ncl"
rep(N, '"This book is new. These books are old. Use this/that with one thing and these/those with more than one."',
    '"This book is new. These books are old. Use this/these for things near you and that/those for things far away; this/that with one thing, these/those with more than one."')
rep(N, "This/that — с одним предметом, these/those — с несколькими.", "This/these — о том, что рядом, that/those — о том, что далеко; this/that — с одним предметом, these/those — с несколькими.")
rep(N, "this/that bitta narsa bilan, these/those bir nechta narsa bilan ishlatiladi.", "this/these yaqindagi, that/those uzoqdagi narsalar uchun; this/that bitta narsa bilan, these/those bir nechta narsa bilan ishlatiladi.")
rep(N, "Притяжательное прилагательное стоит", "Притяжательное местоимение стоит")
V = "a1-core/explanations-kc-verbs.ncl"
rep(V, '"He works in a bank. She goes to school. With he/she/it add -s, or -es after ch, sh, s, x."',
    '"He works in a bank. She goes to school. With he/she/it add -s, or -es after ch, sh, s, x and o."')
rep(V, "а после ch, sh, s, x — -es.", "а после ch, sh, s, x и o — -es.")
rep(V, "he/she/it bilan feʼlga -s, ch, sh, s, x dan keyin -es qoʻshiladi.", "he/she/it bilan feʼlga -s qoʻshiladi, ch, sh, s, x va o dan keyin esa -es qoʻshiladi.")
rep(V, "I/you/we/they bilan feʼl oxiri qoʻshimcha olmaydi.", "I/you/we/they bilan feʼlga qoʻshimcha qoʻshilmaydi.")
K = "a1-core/kcs-nouns.ncl"
rep(K, 'ru = "Притяжательные прилагательные",', 'ru = "Притяжательные местоимения",')
rep(K, 'uz = "Notoʻgʻri koʻplik",', 'uz = "Nomuntazam koʻplik shakllari",')
print("ncl written")
