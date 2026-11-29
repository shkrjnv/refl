import json, sys
p = sys.argv[1]
d = json.load(open(p))
T = {g["topic"]: g for g in d}
def task(topic, start):
    h = [t for t in T[topic]["tasks"] if t["stimulus"].startswith(start)]
    assert len(h) == 1, (topic, start, len(h)); return h[0]
def opt(t, text):
    h = [o for o in t["options"] if o["text"] == text]; assert len(h) == 1, (t["stimulus"], text); return h[0]
def wrong(t, pat):
    h = [w for w in t["expected_wrong"] if w["pattern"] == pat]; assert len(h) == 1; return h[0]
def mis(topic, mid):
    h = [m for m in T[topic]["new_misconceptions"] if m["id"] == mid]; assert len(h) == 1; return h[0]
def hint(t, en, ru, uz): t["hint"] = {"en": en, "ru": ru, "uz": uz}
def repl_why(t, old, new):
    for l in ("en", "ru", "uz"):
        assert old in t["why"][l], (l, t["why"][l]); t["why"][l] = t["why"][l].replace(old, new)

H, S, L, V, W = ("en.gram.have.possession", "en.gram.question.short-answers", "en.gram.imperative.lets",
                 "en.gram.verb.preposition", "en.gram.question.whose")
TI = "en.gram.there-is-are"

# 0. whose: one word, and «Whose is that?» must not become wrong
t = task(W, "___ is that on the desk")
t.update(stimulus="___ dictionary is that on the desk? — It's Ali's.", answer="Whose", accepted=["Whose", "whose"],
         expected_wrong=[{"pattern": "Who", "misconception": "en.mis.whose.who-instead-of-whose"},
                         {"pattern": "Who's", "misconception": "en.mis.whose.whos-contraction-confusion"}])
hint(t, "The reply names the owner of the dictionary.", "Ответ называет владельца словаря.", "Javobda lugʻat egasi aytilgan.")
t["why"] = {"en": "Use Whose before dictionary to ask about the owner: Whose dictionary is that on the desk? — It's Ali's.",
            "ru": "Чтобы спросить о владельце, перед *dictionary* ставится *Whose*: *Whose dictionary is that on the desk? — It's Ali's.*",
            "uz": "Egasini soʻrash uchun *dictionary* dan oldin *Whose* qoʻyiladi: *Whose dictionary is that on the desk? — It's Ali's.*"}

# 1–3. short answers: a bare Yes/No is a correct reply, not an error
opt(task(S, "Do you like green tea"), "Yes.").update(text="Yes, I does.", misconception="en.mis.present.do-does-person")
opt(task(S, "Is Lola at home"), "No.").update(text="No, she aren't.", misconception="en.mis.be.wrong-person")
T[S]["new_misconceptions"] = [m for m in T[S]["new_misconceptions"] if m["id"] != "en.mis.short-answer.bare-yes-no"]
# 4. the be rule was false (Are you…? — Yes, I am)
mis(S, "en.mis.short-answer.wrong-auxiliary")["micro"] = {
 "en": "Use the same kind of verb that starts the question: *Do/Does* → *do/does*, *Can* → *can*, a form of *be* → a form of *be* that fits the new subject (*Is she…? — Yes, she is*; *Are you…? — Yes, I am*).",
 "ru": "В ответе используется тот же глагол, с которого начинается вопрос: *Do/Does* → *do/does*, *Can* → *can*, форма *be* → форма *be*, подходящая к новому подлежащему (*Is she…? — Yes, she is*; *Are you…? — Yes, I am*).",
 "uz": "Javobda savol boshlangan feʼl turi ishlatiladi: *Do/Does* → *do/does*, *Can* → *can*, *be* shakli → yangi egaga mos *be* shakli (*Is she…? — Yes, she is*; *Are you…? — Yes, I am*)."}
# 5–6
wrong(task(S, "Is this your blue notebook"), "are")["misconception"] = "en.mis.be.wrong-person"
wrong(task(S, "Are the children"), "isn't")["misconception"] = "en.mis.be.wrong-person"
# 28
task(S, "Is this your blue notebook")["hint"]["en"] = "After it, write the same verb that begins the question."

# 7–9. whose: wh-word distractors carry the wh-word label
opt(task(W, "___ red bicycle"), "Whose's").update(text="Whom", misconception="en.mis.question.wrong-wh-word")
opt(task(W, "___ blue bag"), "Whom")["misconception"] = "en.mis.question.wrong-wh-word"
opt(task(W, "___ football boots"), "Whom")["misconception"] = "en.mis.question.wrong-wh-word"
# 19–21. whose hints without the answer
hint(task(W, "___ football boots"), "They're Ali's tells you the owner. The question word is the same for one thing or many.",
     "Ответ They're Ali's называет владельца. Вопросительное слово одно и то же для одного предмета и для многих.",
     "*They're Ali's* javobi egasini bildiradi. Soʻroq soʻz bitta narsa uchun ham, koʻp narsa uchun ham bir xil.")
hint(task(W, "___ warm coat"), "The answer It's my father's names the owner, so ask about the owner.",
     "Ответ It's my father's называет владельца, значит, нужен вопрос о владельце.",
     "*It's my father's* javobi egasini bildiradi, demak, egasi haqida soʻrang.")
hint(task(W, "___ white shoes"), "They're my little brother's names the owner, so ask about the owner.",
     "Ответ They're my little brother's называет владельца, значит, нужен вопрос о владельце.",
     "*They're my little brother's* javobi egasini bildiradi, demak, egasi haqida soʻrang.")

# 10. have/has: options a learner would really write
t = task(H, "Lola doesn't")
t.update(stimulus="Lola ___ a red pen in her pencil case.", answer="doesn't have", options=[
    {"text": "doesn't has", "misconception": "en.mis.present.s-after-doesnt"},
    {"text": "isn't have", "misconception": "en.mis.have.be-before-have"},
    {"text": "don't have", "misconception": "en.mis.present.dont-doesnt-person"}])
hint(t, "Lola is she. Which helper goes with she, and what form does the verb take after it?",
     "Lola — это she. Какой вспомогательный глагол нужен с she и в какой форме после него глагол?",
     "Lola — bu *she*. *she* bilan qaysi yordamchi feʼl keladi va undan keyin feʼl qaysi shaklda boʻladi?")
t["why"] = {"en": "With she, the negative is doesn't + base form have: Lola doesn't have a red pen in her pencil case.",
            "ru": "С *she* отрицание — *doesn't* + начальная форма *have*: *Lola doesn't have a red pen in her pencil case.*",
            "uz": "*she* bilan boʻlishsiz shakl — *doesn't* + asosiy shakl *have*: *Lola doesn't have a red pen in her pencil case.*"}
# 11–13. the there is/are transfer, written as a learner would
t = task(H, "My older brother ___")
t.update(stimulus="___ a new blue bicycle.", answer="My older brother has", options=[
    {"text": "My older brother have", "misconception": "en.mis.present.third-person-s"},
    {"text": "My older brother is have", "misconception": "en.mis.have.be-before-have"},
    {"text": "At my older brother there is", "misconception": "en.mis.have.there-is-for-possession", "confuses_with": TI}])
t = task(H, "I ___ two English")
t.update(stimulus="___ two English dictionaries.", answer="I have", options=[
    {"text": "I has", "misconception": "en.mis.have.has-with-non-3sg"},
    {"text": "I am have", "misconception": "en.mis.have.be-before-have"},
    {"text": "At me there are", "misconception": "en.mis.have.there-is-for-possession", "confuses_with": TI}])
repl_why(t, "I have two English dictionaries on my desk.", "I have two English dictionaries.")
t = task(H, "They ___ a quiet garden")
t.update(stimulus="___ a quiet garden in Tashkent.", answer="They have", options=[
    {"text": "They has", "misconception": "en.mis.have.has-with-non-3sg"},
    {"text": "They are have", "misconception": "en.mis.have.be-before-have"},
    {"text": "At them there is", "misconception": "en.mis.have.there-is-for-possession", "confuses_with": TI}])
repl_why(t, "They have a quiet garden behind their house in Tashkent.", "They have a quiet garden in Tashkent.")
# 22
hint(task(H, "You ___ (have)"), "With you, use have on its own, without are.", "С местоимением you используйте have без are.",
     "*you* olmoshi bilan *have* ni *are*siz ishlating.")
# 23. Uzbek: -siz is a suffix
for t in T[H]["tasks"]:
    for f in ("hint", "why"):
        for a, b in (("*am* siz", "*am*siz"), ("*are* siz", "*are*siz"), ("*is* siz", "*is*siz")):
            t[f]["uz"] = t[f]["uz"].replace(a, b)

# 24–25. let's
mis(L, "en.mis.lets.inflected-verb")["micro"]["en"] = "Never add *-ing* or *-s* to the verb after *Let's* or *Let us* (*Let's go*, *Let's eat*, not *Let's going* or *Let us goes*)."
hint(task(L, "It is warm and sunny"), "After Let's, the verb looks the same as in a dictionary.",
     "После Let's глагол стоит в той же форме, что и в словаре.", "*Let's* dan keyin feʼl lugʻatdagi shaklida keladi.")

# 14–18. verb + preposition hints without the preposition
hint(task(V, "I always ___"), "Before an object like English songs, listen needs a preposition. Which one?",
     "Перед дополнением (English songs) глаголу listen нужен предлог. Какой?",
     "*English songs* toʻldiruvchisidan oldin *listen* feʼliga predlog kerak. Qaysi biri?")
hint(task(V, "Please ___"), "look needs a preposition before the thing you see, and it is not on.",
     "Перед тем, на что смотрят, глаголу look нужен предлог, и это не on.",
     "Qaralayotgan narsadan oldin *look* feʼliga predlog kerak, u *on* emas.")
hint(task(V, "Timur is at the bus stop"), "wait needs a preposition before the person you expect.",
     "Перед тем, кого ждут, глаголу wait нужен предлог.", "Kutilayotgan odamdan oldin *wait* feʼliga predlog kerak.")
hint(task(V, "After class"), "talk needs a preposition before the person you speak with.",
     "Перед собеседником глаголу talk нужен предлог.", "Suhbatdoshdan oldin *talk* feʼliga predlog kerak.")
t = task(V, "My parents ___")
hint(t, "Before the object pronoun me, wait needs a preposition.", "Перед местоимением me глаголу wait нужен предлог.",
     "*me* toʻldiruvchi olmoshidan oldin *wait* feʼliga predlog kerak.")
opt(t, "wait in").update(text="wait at")
# 26
t = task(V, "Can I talk")
t["why"] = {"en": "Talk takes to (or with) before you: Can I talk to you for a minute after the lesson?",
            "ru": "После *talk* перед *you* ставится *to* (или *with*): *Can I talk to you for a minute after the lesson?*",
            "uz": "*you* dan oldin *talk* feʼlidan keyin *to* (yoki *with*) qoʻyiladi: *Can I talk to you for a minute after the lesson?*"}

for g in d:
    for t in g["tasks"]:
        for o in t.get("options", []) + t.get("expected_wrong", []):
            assert o["misconception"] != "en.mis.short-answer.bare-yes-no"
json.dump(d, open(p, "w"), ensure_ascii=False, indent=1)
print("applied")
