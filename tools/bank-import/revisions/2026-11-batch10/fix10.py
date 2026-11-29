import json, sys
src, dst = sys.argv[1], sys.argv[2]
d = json.load(open(src))
T = {g["topic"]: g for g in d}
def task(topic, stim_start):
    hits = [t for t in T[topic]["tasks"] if t["stimulus"].startswith(stim_start)]
    assert len(hits) == 1, (topic, stim_start, len(hits)); return hits[0]
def opt(t, text):
    hits = [o for o in t["options"] if o["text"] == text]; assert len(hits) == 1, (t["stimulus"], text); return hits[0]
def wrong(t, pat):
    hits = [w for w in t["expected_wrong"] if w["pattern"] == pat]; assert len(hits) == 1; return hits[0]

# gap marker: the bank uses ___
for g in d:
    for t in g["tasks"]:
        t["stimulus"] = t["stimulus"].replace("***", "___")

# have/has: after doesn't / does the error is the -s, which has its own misconception
opt(task("en.gram.have.possession", "Lola doesn't"), "has")["misconception"] = "en.mis.present.s-after-doesnt"
wrong(task("en.gram.have.possession", "Does your brother"), "has")["misconception"] = "en.mis.present.s-after-does"

# short answers: exact labels
opt(task("en.gram.question.short-answers", "Does your brother play"), "Yes, he do.")["misconception"] = "en.mis.present.do-does-person"
opt(task("en.gram.question.short-answers", "Are your parents"), "Yes, they is.")["misconception"] = "en.mis.be.wrong-person"
wrong(task("en.gram.question.short-answers", "Does Timur drink"), "don't")["misconception"] = "en.mis.present.dont-doesnt-person"

# let's: natural sentences
t = task("en.gram.imperative.lets", "That bus is very crowded")
t["stimulus"] = "This bus is very crowded. ___ on it."
for l, w in {"en": "Use Let's not + base verb get without don't or to: Let's not get on it.",
             "ru": "Используется *Let's not* + начальная форма *get* без *don't* и *to*: *Let's not get on it.*",
             "uz": "*don't* va *to*siz *Let's not* + asosiy feʼl *get* ishlatiladi: *Let's not get on it.*"}.items():
    t["why"][l] = w
t = task("en.gram.imperative.lets", "Timur is sleeping")
t["stimulus"] = "Timur is sleeping in his room. ___ any noise."
for l in ("en", "ru", "uz"):
    t["why"][l] = t["why"][l].replace("loud noise", "any noise")

# verb + preposition: natural sentence
t = task("en.gram.verb.preposition", "Timur is standing at the bus stop")
t["stimulus"] = "Timur is at the bus stop. He has to ___ his friend for ten minutes."
for l in ("en", "ru", "uz"):
    t["why"][l] = t["why"][l].replace("Timur is standing at the bus stop to wait for his friend.", "Timur is at the bus stop. He has to wait for his friend for ten minutes.")
assert "ten minutes" in t["why"]["en"]

# whose: «Whose is this bag?» is correct English (whose without a noun),
# so the misconception that calls it wrong goes, and so do its options.
g = T["en.gram.question.whose"]
g["new_misconceptions"] = [m for m in g["new_misconceptions"] if m["id"] != "en.mis.whose.separated-from-noun"]
be = "en.mis.be.wrong-person"
o = opt(task("en.gram.question.whose", "___ on the teacher's desk"), "Whose is notebook"); o.update(text="Whose notebook are", misconception=be)
o = opt(task("en.gram.question.whose", "___? — It's our English"), "Whose is this black umbrella"); o.update(text="Whose black umbrella are this", misconception=be)
o = opt(task("en.gram.question.whose", "___? — They're my sister's"), "Whose are these keys"); o.update(text="Whose keys is these", misconception=be)
# wh-word distractors that no learner would pick next to «It's Lola's»
opt(task("en.gram.question.whose", "___ blue bag"), "Where").update(text="Whom", misconception="en.mis.whose.who-instead-of-whose")
opt(task("en.gram.question.whose", "___ red bicycle"), "When").update(text="Whose's", misconception="en.mis.whose.whos-contraction-confusion")
opt(task("en.gram.question.whose", "___ football boots"), "Why").update(text="Whom", misconception="en.mis.whose.who-instead-of-whose")
for tt in g["tasks"]:
    for o in tt.get("options", []):
        assert o["misconception"] != "en.mis.whose.separated-from-noun"
json.dump(d, open(dst, "w"), ensure_ascii=False, indent=1)
print("ok")
