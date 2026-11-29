# Already applied to content/a1-core/bank/source; kept as the record of what changed and why.
# Usage (on unrevised sources): python3 <this> content/a1-core/bank/source
# Revision of the A1 bank after the guessing audit (2026-11-29):
# every choice task gets a fourth plausible option, gaps that listed the
# answer set lose the list, hints stop assembling the answer.
import json, glob, sys

def M(s):
    return None if s is None else "en.mis." + s

def H(en, ru, uz):
    return {"en": en, "ru": ru, "uz": uz}

# --- reusable hints -------------------------------------------------------
H_NEG_WITH = lambda subj: H(
    f"Which negative helper goes with {subj}, and does the main verb keep -s after it?",
    f"Какой вспомогательный глагол нужен для отрицания с {subj} и остаётся ли -s у основного глагола?",
    f"*{subj}* bilan inkor uchun qaysi yordamchi feʼl kerak va asosiy feʼlda *-s* qoladimi?")
H_AFTER_CAN = H(
    "What form does the verb take after can?",
    "Какая форма глагола идёт после can?",
    "*can* dan keyin feʼl qaysi shaklda boʻladi?")
H_CAN_NEG = H(
    "How does can make its negative? Does it need a helper like don't?",
    "Как can образует отрицание? Нужен ли ему вспомогательный глагол вроде don't?",
    "*can* inkor shaklini qanday yasaydi? Unga *don't* kabi yordamchi feʼl kerakmi?")
H_CAN_Q = H(
    "In a question, can comes before the subject. What form does the next verb take?",
    "В вопросе can стоит перед подлежащим. Какая форма у следующего глагола?",
    "Savolda *can* egadan oldin keladi. Keyingi feʼl qaysi shaklda boʻladi?")
H_IMP = H(
    "This is an instruction to someone. Does it need a subject or to?",
    "Это просьба или указание. Нужны ли подлежащее или to?",
    "Bu buyruq yoki iltimos. Unda ega yoki *to* kerakmi?")
H_IMP_NEG = H(
    "How do you tell someone not to do something?",
    "Как сказать кому-то не делать что-то?",
    "Kimgadir biror ishni qilmaslikni qanday aytiladi?")
H_ADJ_POS = H(
    "In English, where does a describing word go: before or after the noun?",
    "Где в английском стоит слово-описание: перед существительным или после?",
    "Ingliz tilida sifat otdan oldin keladimi yoki keyinmi?")
H_ADJ_BE = H(
    "Does the sentence have a verb? And can an adjective take -s?",
    "Есть ли в предложении глагол? И может ли прилагательное получить -s?",
    "Gapda feʼl bormi? Sifatga *-s* qoʻshiladimi?")
H_ADJ_PL = H(
    "Where does a describing word go, and does it change before a plural noun?",
    "Где стоит слово-описание и меняется ли оно перед существительным во множественном числе?",
    "Sifat qayerda turadi va koʻplikdagi otdan oldin oʻzgaradimi?")
H_POSS_ONE = lambda what, en_owner, ru_owner, uz_owner: H(
    f"The {what} belongs to {en_owner}. How does English show that?",
    f"Это принадлежит {ru_owner}. Как это показывают в английском?",
    f"Bu {uz_owner} tegishli. Ingliz tilida buni qanday koʻrsatiladi?")
H_POSS_PL = lambda w: H(
    f"{w} is plural and already ends in -s. How do you show that it owns something?",
    f"{w} — множественное число и уже оканчивается на -s. Как показать, что ему что-то принадлежит?",
    f"*{w}* koʻplikda va *-s* bilan tugaydi. Unga biror narsa tegishli ekanini qanday koʻrsatiladi?")
H_PART = lambda w: H(
    f"A {w} is a thing, not a person. How do we name a part of a thing?",
    f"{w} — это предмет, а не человек. Как назвать часть предмета?",
    f"*{w}* — odam emas, narsa. Narsaning qismi qanday aytiladi?")
H_COUNT = lambda w: H(
    f"Can you count {w}?",
    f"Можно ли посчитать {w}?",
    f"*{w}* ni sanash mumkinmi?")
H_SENT = lambda cue: H(
    f"Look at {cue}: what kind of sentence is this?",
    f"Посмотрите на {cue}: какое это предложение?",
    f"*{cue}* ga qarang: bu qanday gap?")
H_ORDQ = H(
    "Is this an ordinary question or an offer?",
    "Это обычный вопрос или предложение-угощение?",
    "Bu oddiy savolmi yoki taklifmi?")
H_WH = lambda ans, kinds_en, kinds_ru, kinds_uz: H(
    f"What does the answer {ans} tell you: {kinds_en}?",
    f"Что сообщает ответ {ans}: {kinds_ru}?",
    f"*{ans}* javobi nimani bildiradi: {kinds_uz}?")
H_FREQ_BE = lambda adv: H(
    f"Find the verb be. Where do words like {adv} stand with be?",
    f"Найдите глагол be. Где стоят слова вроде {adv} рядом с be?",
    f"*be* feʼlini toping. *{adv}* kabi soʻzlar *be* bilan qayerda turadi?")
H_FREQ_VERB = lambda adv: H(
    f"With a main verb, where does a frequency word like {adv} go?",
    f"Где стоит слово частоты вроде {adv} при основном глаголе?",
    f"Asosiy feʼl bilan *{adv}* kabi takrorlik soʻzi qayerda turadi?")
H_NEVER = H(
    "Never is already negative. Does it need don't?",
    "Never уже отрицательное. Нужно ли с ним don't?",
    "*never* allaqachon inkor maʼnosida. Unga *don't* kerakmi?")

P = {}
def p(group, i, **kw):
    P[(group, i)] = kw

# --- batch 1 --------------------------------------------------------------
for i, (t, m) in enumerate([("Its", "pronoun.possessive-as-subject"), ("his", "pronoun.possessive-as-subject"),
                            ("It", "pronoun.wrong-gender-number"), ("its", "pronoun.possessive-as-subject"),
                            ("My", "pronoun.possessive-as-subject"), ("their", "pronoun.possessive-as-subject")]):
    p("pronoun-subject", i, add=[(t, m)])
for i, t in enumerate(["am", "are", "be", "be", "be", "be"]):
    p("be-affirmative", i, add=[(t, "be.wrong-person" if t != "be" else "be.uninflected-base")])
p("plural-regular", 0, add=[("book's", None)])
p("plural-regular", 1, add=[("bus's", None)])
p("plural-regular", 2, add=[("cityes", "plural.unnecessary-es")])
p("plural-regular", 3, add=[("box's", None)])
p("plural-regular", 4, add=[("boyes", "plural.unnecessary-es")])
p("plural-regular", 5, add=[("dish's", None)])

# --- batch 2 --------------------------------------------------------------
p("be-negative", 0, add=[("isn't", "be.wrong-person")])
p("be-negative", 1, add=[("not", "be.drop-copula")])
p("be-negative", 2, add=[("not", "be.drop-copula")])
p("be-negative", 3, add=[("are not", "be.wrong-person")], hint=H(
    "This shop is one thing. Which form of be goes with it, and where does not go?",
    "This shop — это одна вещь. Какая форма be подходит и где стоит not?",
    "*This shop* — bitta narsa. Unga *be* ning qaysi shakli mos keladi va *not* qayerda turadi?"))
p("be-negative", 4, add=[("don't", "be.do-support-negative")])
p("be-negative", 5, add=[("not", "be.drop-copula")])
p("be-questions", 0, add=[("Am", "be.wrong-person")])
p("be-questions", 1, add=[("Do", "be.do-support-question")])
p("be-questions", 2, add=[("does", "be.do-support-question")])
p("be-questions", 3, add=[("does", "be.do-support-question")])
p("be-questions", 4, add=[("Does", "be.do-support-question")])
p("be-questions", 5, add=[("do", "be.do-support-question")])
p("be-questions", 9, hint=H("In a question, the verb comes before the subject.",
                            "В вопросе глагол стоит перед подлежащим.",
                            "Savolda feʼl egadan oldin keladi."))
p("there-is-are", 0, add=[("It is", "there.it-instead-of-there")])
p("there-is-are", 1, add=[("Have", "there.have-instead-of-there")])
p("there-is-are", 2, add=[("It has", "there.have-instead-of-there")])
p("there-is-are", 3, add=[("It is", "there.it-instead-of-there")])
p("there-is-are", 4, add=[("it is", "there.it-instead-of-there")])
p("there-is-are", 5, add=[("it is", "there.it-instead-of-there")])
p("present-affirmative", 0, add=[("going", "present.bare-ing-without-be")])
p("present-affirmative", 1, add=[("are live", "be.am-agree")])
p("present-affirmative", 2, add=[("playing", "present.bare-ing-without-be")])
p("present-affirmative", 3, add=[("speaking", "present.bare-ing-without-be")], hint=H(
    "This is about what is always true. Which form of the verb goes with You?",
    "Речь о том, что верно всегда. Какая форма глагола нужна после You?",
    "Gap doim toʻgʻri boʻlgan narsa haqida. *You* bilan feʼlning qaysi shakli keladi?"))
p("present-affirmative", 4, add=[("are work", "be.am-agree")])
p("present-affirmative", 5, add=[("drinking", "present.bare-ing-without-be")])
p("present-affirmative", 6, hint=H("Does the verb change after I?", "Меняется ли глагол после I?",
                                   "*I* dan keyin feʼl oʻzgaradimi?"))
p("present-affirmative", 9, hint=H("Does the verb change after You?", "Меняется ли глагол после You?",
                                   "*You* dan keyin feʼl oʻzgaradimi?"))
p("present-third-person", 0, add=[("is work", "be.am-agree")])
p("present-third-person", 1, add=[("is rain", "be.am-agree")], hint=H(
    "Check the subject It. What happens to the verb after he, she and it?",
    "Посмотрите на подлежащее It. Что происходит с глаголом после he, she и it?",
    "*It* egasiga qarang. *he*, *she* va *it* dan keyin feʼl qanday oʻzgaradi?"))
p("present-third-person", 2, add=[("going", "present.bare-ing-without-be")])
p("present-third-person", 3, add=[("is study", "be.am-agree")])
p("present-third-person", 4, add=[("writing", "present.bare-ing-without-be")])
p("present-third-person", 5, add=[("is stop", "be.am-agree")])
p("present-third-person", 6, hint=H("The subject is She. What does the verb need?",
                                    "Подлежащее — She. Что нужно глаголу?",
                                    "Ega — *She*. Feʼlga nima kerak?"))
p("present-third-person", 7, hint=H("Look at the letter before -y in play.",
                                    "Посмотрите на букву перед -y в play.",
                                    "*play* da *-y* dan oldingi harfga qarang."))
p("present-third-person", 8, hint=H("Watch ends in -ch. Which ending follows -ch with he?",
                                    "Watch оканчивается на -ch. Какое окончание идёт после -ch с he?",
                                    "*watch* *-ch* bilan tugaydi. *he* bilan *-ch* dan keyin qaysi qoʻshimcha keladi?"))
p("present-negative", 0, add=[("am not drink", "present.be-in-do-negative")])
p("present-negative", 1, add=[("isn't work", "present.be-in-do-negative")], hint=H_NEG_WITH("He"))
p("present-negative", 2, add=[("not go", "present.no-do")])
p("present-negative", 3, add=[("don't eat", "present.dont-doesnt-person")], hint=H_NEG_WITH("She"))
p("present-negative", 4, add=[("not play", "present.no-do")], hint=H_NEG_WITH("My older brother"))
p("present-negative", 5, add=[("aren't stop", "present.be-in-do-negative")])
p("present-negative", 6, hint=H_NEG_WITH("They"))
p("present-negative", 7, hint=H_NEG_WITH("She"))
p("present-negative", 8, hint=H_NEG_WITH("You"))
p("present-negative", 10, hint=H_NEG_WITH("Lola"))

# --- batch 3 --------------------------------------------------------------
p("present-questions", 0, add=[("Is", "present.be-in-do-question")])
p("present-questions", 1, add=[("Are", "present.be-in-do-question")])
p("present-questions", 2, add=[("to go", None)])
p("present-questions", 3, add=[("is", "present.be-in-do-question")])
p("present-questions", 4, add=[("are", "present.be-in-do-question")])
p("present-questions", 5, add=[("Is", "present.be-in-do-question")])
H_DOQ = lambda subj, verb, wh=None: H(
    (f"Which helper goes after {wh}" if wh else "Which helper starts the question") + f" with {subj}, and what form does {verb} take?",
    (f"Какой вспомогательный глагол идёт после {wh}" if wh else "С какого вспомогательного глагола начинается вопрос") + f" с {subj} и какая форма у {verb}?",
    (f"*{wh}* dan keyin" if wh else "Savol boshida") + f" *{subj}* bilan qaysi yordamchi feʼl keladi va *{verb}* qaysi shaklda boʻladi?")
p("present-questions", 8, hint=H_DOQ("you", "work"))
p("present-questions", 9, hint=H_DOQ("she", "read"))
p("present-questions", 10, hint=H_DOQ("your parents", "shop", "Where"))
p("present-questions", 11, hint=H_DOQ("your brother", "eat", "What"))
p("continuous-affirmative", 0, add=[("is reading", "be.wrong-person")])
p("continuous-affirmative", 1, add=[("is stop", "continuous.missing-ing")], hint=H(
    "Look! and now show that the action is happening at this moment.",
    "Look! и now показывают, что действие происходит прямо сейчас.",
    "*Look!* va *now* harakat ayni paytda boʻlayotganini koʻrsatadi."))
p("continuous-affirmative", 2, add=[("speaking", "present.bare-ing-without-be")])
p("continuous-affirmative", 3, add=[("are play", "continuous.missing-ing")])
p("continuous-affirmative", 4, add=[("cooking", "present.bare-ing-without-be")], hint=H(
    "My mother and sister are two people (they). What does the verb need for an action happening now?",
    "My mother and sister — два человека (they). Что нужно глаголу для действия, которое идёт сейчас?",
    "*My mother and sister* — ikki kishi (*they*). Hozir boʻlayotgan harakat uchun feʼlga nima kerak?"))
p("continuous-affirmative", 5, add=[("raining", "present.bare-ing-without-be")])
H_TWO = lambda cue, subj: H(
    f"{cue} shows an action in progress. Which two parts does the verb need with {subj}?",
    f"{cue} — действие идёт сейчас. Из каких двух частей состоит глагол с {subj}?",
    f"*{cue}* — harakat hozir davom etmoqda. *{subj}* bilan feʼl qaysi ikki qismdan iborat?")
p("continuous-affirmative", 6, hint=H_TWO("Right now", "I"))
p("continuous-affirmative", 7, hint=H_TWO("At the moment", "She"))
p("continuous-affirmative", 8, hint=H(
    "Which two parts does the verb need with We? Check the spelling: sit ends in one vowel + t.",
    "Из каких двух частей состоит глагол с We? Проверьте написание: sit кончается на одну гласную и t.",
    "*We* bilan feʼl qaysi ikki qismdan iborat? Imloga qarang: *sit* bitta unli va *t* bilan tugaydi."))
p("continuous-affirmative", 9, hint=H(
    "Which two parts does the verb need with He? Check what happens to the final -e of write.",
    "Из каких двух частей состоит глагол с He? Проверьте, что происходит с -e на конце write.",
    "*He* bilan feʼl qaysi ikki qismdan iborat? *write* oxiridagi *-e* ga nima boʻlishini tekshiring."))
p("continuous-affirmative", 10, hint=H(
    "The boys is plural (they). Check the spelling: run ends in one vowel + n.",
    "The boys — множественное число (they). Проверьте написание: run кончается на одну гласную и n.",
    "*The boys* — koʻplik (*they*). Imloga qarang: *run* bitta unli va *n* bilan tugaydi."))
p("continuous-questions", 0, add=[("Am", "be.wrong-person")])
p("continuous-questions", 1, add=[("Do", "be.do-support-question")])
p("continuous-questions", 2, add=[("plaing", "continuous.ing-spelling")], hint=H(
    "The question starts with Are and asks about this moment. Which form of the verb follows the subject?",
    "Вопрос начинается с Are и спрашивает о том, что идёт сейчас. Какая форма глагола после подлежащего?",
    "Savol *Are* bilan boshlanadi va hozirgi payt haqida. Egadan keyin feʼlning qaysi shakli keladi?"))
p("continuous-questions", 3, add=[("do", "be.do-support-question")])
p("continuous-questions", 4, add=[("does", "be.do-support-question")])
p("continuous-questions", 5, add=[("Do", "be.do-support-question")])
p("continuous-questions", 8, hint=H(
    "What starts the question with you, and which form does read take for an action now?",
    "С чего начинается вопрос с you и какая форма read нужна для действия сейчас?",
    "*you* bilan savol nima bilan boshlanadi va hozirgi harakat uchun *read* qaysi shaklda boʻladi?"))
p("continuous-questions", 9, hint=H("Check the spelling: what happens to the final -e of write?",
                                    "Проверьте написание: что происходит с -e на конце write?",
                                    "Imloga qarang: *write* oxiridagi *-e* ga nima boʻladi?"))
p("continuous-questions", 10, hint=H(
    "Timur and Ali are two people (they). Which form of be comes after Where? Check the spelling of run.",
    "Timur and Ali — два человека (they). Какая форма be идёт после Where? Проверьте написание run.",
    "*Timur and Ali* — ikki kishi (*they*). *Where* dan keyin *be* ning qaysi shakli keladi? *run* imlosini tekshiring."))
p("continuous-questions", 11, hint=H(
    "Your little brother is he. Which form of be comes after Why, and where does the subject go?",
    "Your little brother — это he. Какая форма be идёт после Why и где стоит подлежащее?",
    "*Your little brother* — *he*. *Why* dan keyin *be* ning qaysi shakli keladi va ega qayerda turadi?"))

# --- batch 4 --------------------------------------------------------------
p("can-ability", 0, add=[("cans swim", "can.third-person-s")], hint=H_AFTER_CAN)
p("can-ability", 1, add=[("not can drive", "can.not-before-can")], hint=H_CAN_NEG,
  stimulus="I ___ a car because I am twelve.",
  why_replace=[("sixteen", "twelve"), ("16", "12")])
p("can-ability", 2, add=[("can to speak", "can.to-infinitive")], hint=H(
    "Does can change after My brother? And the verb after it?",
    "Меняется ли can после My brother? А глагол после него?",
    "*My brother* dan keyin *can* oʻzgaradimi? Undan keyingi feʼl-chi?"))
p("can-ability", 3, add=[("can't to come", "can.to-infinitive")], hint=H_CAN_NEG)
p("can-ability", 4, add=[("Do", "present.do-does-person")], hint=H(
    "The question asks if she is able to ride. Which word asks about ability, and does it change after she?",
    "Вопрос о том, умеет ли она кататься. Какое слово спрашивает об умении и меняется ли оно после she?",
    "Savol u ucha olish-olmasligi haqida. Qaysi soʻz qobiliyat haqida soʻraydi va u *she* dan keyin oʻzgaradimi?"))
p("can-ability", 5, add=[("cans write", "can.third-person-s")], hint=H_AFTER_CAN)
p("can-ability", 6, hint=H_AFTER_CAN)
p("can-ability", 7, hint=H_CAN_NEG)
p("can-ability", 8, hint=H("Lola is she. Do can and cook change after she?",
                           "Lola — это she. Меняются ли can и cook после she?",
                           "*Lola* — *she*. *she* dan keyin *can* va *cook* oʻzgaradimi?"))
p("can-ability", 9, hint=H_CAN_NEG)
p("can-ability", 10, hint=H_CAN_Q)
p("can-ability", 11, hint=H_CAN_NEG)
p("can-requests", 0, add=[("Can I to", "can.to-infinitive")], hint=H(
    "You are asking for permission. What comes first in the question: can or I?",
    "Вы просите разрешения. Что идёт первым в вопросе: can или I?",
    "Siz ruxsat soʻrayapsiz. Savolda birinchi nima keladi: *can* yoki *I*?"))
p("can-requests", 1, add=[("Can you to", "can.to-infinitive")], hint=H(
    "You are asking for help. What comes first in the question: can or you?",
    "Вы просите о помощи. Что идёт первым в вопросе: can или you?",
    "Siz yordam soʻrayapsiz. Savolda birinchi nima keladi: *can* yoki *you*?"))
p("can-requests", 2, add=[("uses", "can.third-person-s")], hint=H_AFTER_CAN)
p("can-requests", 3, add=[("says", "can.third-person-s")], hint=H_AFTER_CAN)
p("can-requests", 4, add=[("I can", "question.word-order")])
p("can-requests", 5, add=[("shows", "can.third-person-s")], hint=H_AFTER_CAN)
for i in range(6, 12):
    p("can-requests", i, hint=H_CAN_Q)
p("imperative", 0, add=[("Closing", "present.bare-ing-without-be")], hint=H_IMP)
p("imperative", 1, add=[("No run", "imperative.no-dont")], hint=H_IMP_NEG)
p("imperative", 2, add=[("You open", "imperative.include-subject")], hint=H_IMP)
p("imperative", 3, add=[("Doesn't touch", "imperative.doesnt-instead-of-dont")], hint=H_IMP_NEG)
p("imperative", 4, add=[("doesn't be", "imperative.doesnt-instead-of-dont")], hint=H(
    "Late is an adjective. Which verb goes before an adjective, and how do you make an instruction negative?",
    "Late — прилагательное. Какой глагол нужен перед прилагательным и как сделать указание отрицательным?",
    "*late* — sifat. Sifatdan oldin qaysi feʼl keladi va buyruqni qanday inkor qilinadi?"))
p("imperative", 5, add=[("listening", "present.bare-ing-without-be")], hint=H(
    "Please starts an instruction. Which form does the verb take in an instruction?",
    "Please начинает просьбу. Какая форма глагола нужна в просьбе?",
    "*Please* iltimosni boshlaydi. Iltimosda feʼl qaysi shaklda boʻladi?"))
p("imperative", 6, hint=H_IMP)
p("imperative", 7, hint=H_IMP_NEG)
p("imperative", 8, hint=H_IMP)
p("imperative", 9, hint=H_IMP_NEG)
p("imperative", 11, hint=H_IMP_NEG)

# --- batch 6 --------------------------------------------------------------
p("pronoun-object", 0, add=[("mine", "pronoun.possessive-as-object")], hint=H(
    "Which form of I goes after a verb like call?",
    "Какая форма I идёт после глагола вроде call?",
    "*call* kabi feʼldan keyin *I* ning qaysi shakli keladi?"))
p("pronoun-object", 1, add=[("his", "pronoun.possessive-as-object")])
p("pronoun-object", 2, add=[("their", "pronoun.possessive-as-object")])
p("pronoun-object", 3, add=[("ours", "pronoun.possessive-as-object")], hint=H(
    "Which form of we goes after a verb like help?",
    "Какая форма we идёт после глагола вроде help?",
    "*help* kabi feʼldan keyin *we* ning qaysi shakli keladi?"))
p("pronoun-object", 4, add=[("hers", "pronoun.possessive-as-object")])
p("pronoun-object", 5, add=[("its", "pronoun.possessive-as-object")])
p("pronoun-object", 11, hint=H("Does it change after a verb like like?",
                               "Меняется ли it после глагола вроде like?",
                               "*like* kabi feʼldan keyin *it* oʻzgaradimi?"))
p("possessive-adjectives", 0, add=[("mine", "possessive.plural-s-on-adjective")])
p("possessive-adjectives", 1, add=[("him", "possessive.pronoun-before-noun")])
p("possessive-adjectives", 2, add=[("hers", "possessive.plural-s-on-adjective")])
p("possessive-adjectives", 3, add=[("them", "possessive.pronoun-before-noun")])
p("possessive-adjectives", 4, add=[("us", "possessive.pronoun-before-noun")], hint=H(
    "Which word shows that the parents belong to us?",
    "Какое слово показывает, что parents — наши?",
    "Qaysi soʻz *parents* bizniki ekanini koʻrsatadi?"))
p("possessive-adjectives", 5, add=[("her", "possessive.wrong-owner-gender")])
p("possessive-adjectives", 11, hint=H(
    "Which form of it shows ownership? Careful: it's means it is.",
    "Какая форма it показывает принадлежность? Осторожно: it's значит it is.",
    "*it* ning qaysi shakli egalikni bildiradi? Ehtiyot boʻling: *it's* — bu *it is*."))
p("possessive-s", 0, add=[("My sister bag", "possessive.missing-apostrophe")],
  hint=H_POSS_ONE("bag", "one person, my sister", "одному человеку, сестре", "bitta odamga, opamga"))
p("possessive-s", 1, add=[("the bowl of cat", "possessive.of-for-people")], hint=H(
    "The bowl belongs to an animal. Does it take 's, like a person, or of, like a thing?",
    "Миска принадлежит животному. С ним 's, как с человеком, или of, как с предметом?",
    "Idish hayvonga tegishli. Unga odamdagidek *'s* qoʻyiladimi yoki narsadagidek *of*?"))
p("possessive-s", 2, add=[("My parent house", "possessive.missing-apostrophe")], hint=H_POSS_PL("Parents"))
p("possessive-s", 3, add=[("the pages top", "possessive.missing-apostrophe")], hint=H_PART("page"))
p("possessive-s", 4, add=[("the notebooks of students", "possessive.of-for-people")], hint=H_POSS_PL("Students"))
p("possessive-s", 5, add=[("the middle of road", "possessive.s-for-things")], hint=H_PART("road"))
p("possessive-s", 6, hint=H_POSS_ONE("football", "Timur", "Тимуру", "Timurga"))
p("possessive-s", 7, hint=H("Whose mother is it? How does English show that she is Lola's?",
                            "Чья это мама? Как в английском показать, что она мама Лолы?",
                            "Bu kimning onasi? Ingliz tilida u Lolaning onasi ekanini qanday koʻrsatiladi?"))
p("possessive-s", 8, hint=H_POSS_ONE("house", "one dog", "одной собаке", "bitta itga"))
p("possessive-s", 9, hint=H_POSS_PL("Boys"))
p("possessive-s", 10, hint=H_PART("bag"))
p("possessive-s", 11, hint=H_POSS_PL("Teachers"))

# --- batch 7 --------------------------------------------------------------
p("plural-irregular", 0, add=[("child", "noun.singular-after-number")])
p("plural-irregular", 1, add=[("mens", "plural.double-plural-s")])
p("plural-irregular", 2, add=[("toothes", "plural.regular-s-on-irregular")])
p("plural-irregular", 3, add=[("persones", "plural.regular-s-on-irregular")])
p("plural-irregular", 4, add=[("foot", "noun.singular-after-number")])
p("plural-irregular", 5, add=[("woman", "noun.singular-after-number")])
for i, t in enumerate(["Those", "These", "That", "This", "that", "these"]):
    p("demonstratives", i, add=[(t, "demonstrative.number-mismatch")])
# Gaps: the bracket gives the singular, the context is plural, so the
# learner produces these/those without seeing them.
def demo(i, stim, ans, wrong_num, wrong_dist, noun_en, noun_ru, noun_uz, where, en_s, ru_s, uz_s, near):
    near_en = "near" if near else "far"
    near_ru = "близко" if near else "далеко"
    near_uz = "yaqinda" if near else "uzoqda"
    p("demonstratives", i, stimulus=stim, answer=ans,
      accepted=[ans, ans.lower()] if ans[0].isupper() else [ans],
      ew=[(wrong_num, "demonstrative.number-mismatch"), (wrong_dist, "demonstrative.distance-mismatch")],
      hint=H(f"Count the {noun_en} and check the distance: {where}.",
             f"Посчитайте, сколько здесь {noun_ru}, и проверьте расстояние: {where}.",
             f"*{noun_uz}* sonini sanang va masofaga qarang: *{where}*."),
      why=H(f"Plural and {near_en}: {ans.lower()}. {en_s}",
            f"Множественное число и {near_ru}: *{ans.lower()}*. *{ru_s}*",
            f"Koʻplik va {near_uz}: *{ans.lower()}*. *{uz_s}*"))
demo(6, "___ (this) green notebooks here on my desk are mine.", "These", "This", "Those",
     "notebooks", "тетрадей", "notebooks", "here on my desk",
     "These green notebooks here on my desk are mine.", "These green notebooks here on my desk are mine.",
     "These green notebooks here on my desk are mine.", True)
demo(7, "___ (that) children over there in the park are my cousins.", "Those", "That", "These",
     "children", "детей", "children", "over there in the park",
     "Those children over there in the park are my cousins.", "Those children over there in the park are my cousins.",
     "Those children over there in the park are my cousins.", False)
demo(8, "I like ___ (this) warm shoes here in my bag.", "these", "this", "those",
     "shoes", "ботинок", "shoes", "here in my bag",
     "I like these warm shoes here in my bag.", "I like these warm shoes here in my bag.",
     "I like these warm shoes here in my bag.", True)
demo(9, "Look at ___ (that) small birds high in that tree.", "those", "that", "these",
     "birds", "птиц", "birds", "high in that tree",
     "Look at those small birds high in that tree.", "Look at those small birds high in that tree.",
     "Look at those small birds high in that tree.", False)
demo(10, "___ (this) English dictionaries in my hands are very useful.", "These", "This", "Those",
     "dictionaries", "словарей", "dictionaries", "in my hands",
     "These English dictionaries in my hands are very useful.", "These English dictionaries in my hands are very useful.",
     "These English dictionaries in my hands are very useful.", True)
demo(11, "Who are ___ (that) two men standing over there?", "those", "that", "these",
     "men", "мужчин", "men", "standing over there",
     "Who are those two men standing over there?", "Who are those two men standing over there?",
     "Who are those two men standing over there?", False)
p("adjective-position", 0, add=[("red car", "article.omission-l1")], hint=H_ADJ_POS)
p("adjective-position", 1, add=[("big is", None)], hint=H_ADJ_BE)
p("adjective-position", 2, add=[("big shop", "noun.singular-after-number")], hint=H_ADJ_PL)
p("adjective-position", 3, add=[("fresh are", None)], hint=H_ADJ_BE)
p("adjective-position", 4, add=[("warm coat", "article.omission-l1")], hint=H_ADJ_POS)
p("adjective-position", 5, add=[("easy are", None)], hint=H_ADJ_BE)
p("adjective-position", 6, hint=H_ADJ_POS)
p("adjective-position", 7, hint=H("Does the sentence need a verb before cold?",
                                  "Нужен ли глагол перед cold?",
                                  "*cold* dan oldin feʼl kerakmi?"))
p("adjective-position", 8, hint=H("Does an adjective change before a plural noun?",
                                  "Меняется ли прилагательное перед существительным во множественном числе?",
                                  "Sifat koʻplikdagi otdan oldin oʻzgaradimi?"))
p("adjective-position", 9, hint=H_ADJ_POS)
p("adjective-position", 10, hint=H_ADJ_BE)
p("adjective-position", 11, hint=H_ADJ_PL)

# --- batch 8 --------------------------------------------------------------
GW = "instr.gap-fill-word"
place_add = ["into"] * 6
for i in range(6):
    p("preposition-place", i, add=[("into", None)])
p("preposition-place", 1, add=[("into", None)], hint=H(
    "A door is not a room or a surface. It is a point in the room.",
    "Дверь — не комната и не поверхность. Это точка в комнате.",
    "Eshik — xona ham, sirt ham emas. U xonadagi bir nuqta."))
p("preposition-place", 2, add=[("into", None)], hint=H(
    "Is the clock inside the wall or on its surface?",
    "Часы внутри стены или на её поверхности?",
    "Soat devor ichidami yoki uning sirtidami?"))
p("preposition-place", 3, add=[("into", None)], hint=H(
    "Tashkent is a city: a big area you live inside.",
    "Ташкент — город: большое пространство, внутри которого живут.",
    "Toshkent — shahar, yaʼni ichida yashaladigan katta hudud."))
p("preposition-place", 4, add=[("into", None)], hint=H(
    "A bus stop is a point on the street, not a room or a surface.",
    "Остановка — точка на улице, а не комната и не поверхность.",
    "Bekat — koʻchadagi bir nuqta, xona ham, sirt ham emas."))
p("preposition-place", 5, add=[("into", None)], hint=H(
    "A kitchen is a room, and your mother is inside it.",
    "Кухня — комната, и мама внутри неё.",
    "Oshxona — xona, onam uning ichida."))
def gapw(group, i, stim=None, accepted=None, hint=None, why=None, **kw):
    d = dict(instruction=GW, hint=hint, **kw)
    if stim: d["stimulus"] = stim
    if accepted: d["accepted"] = accepted
    if why: d["why"] = why
    P[(group, i)] = d
gapw("preposition-place", 6, "Put your English books ___ your school bag.", ["in", "into"],
     H("Will the books be inside the bag or on top of it?", "Книги будут внутри сумки или сверху?",
       "Kitoblar sumka ichida boʻladimi yoki ustida?"))
gapw("preposition-place", 7, "The cat is sleeping ___ the warm floor.", None,
     H("The floor is a surface.", "Пол — это поверхность.", "Pol — sirt."))
gapw("preposition-place", 8, "My little sister is ___ home today.", None,
     H("Home without the is a special case, like work and school.",
       "home без the — особый случай, как work и school.",
       "*the* siz *home* — *work* va *school* kabi alohida holat."))
gapw("preposition-place", 9, "Open the box: there are five red apples ___ it.", ["in", "inside"],
     H("Where are the apples when you open the box?", "Где яблоки, когда вы открываете коробку?",
       "Qutini ochganingizda olmalar qayerda?"),
     H("Things inside a box are in it: Open the box: there are five red apples in it.",
       "То, что внутри коробки, — *in*: *Open the box: there are five red apples in it.*",
       "Quti ichidagi narsalar uchun *in* ishlatiladi: *Open the box: there are five red apples in it.*"))
gapw("preposition-place", 10, "Timur is ___ work now; he finishes at six.", None,
     H("Work without the is a special case, like home and school.",
       "work без the — особый случай, как home и school.",
       "*the* siz *work* — *home* va *school* kabi alohida holat."),
     H("Use at with work, home and school without the: Timur is at work now; he finishes at six.",
       "С work, home и school без the ставится *at*: *Timur is at work now; he finishes at six.*",
       "*the* siz *work*, *home* va *school* bilan *at* ishlatiladi: *Timur is at work now; he finishes at six.*"))
gapw("preposition-place", 11, "Please put the clean cups ___ the top shelf.", None,
     H("A shelf is a flat surface.", "Полка — ровная поверхность.", "Javon — tekis sirt."))
time_add = [("in the", "preposition.time"), ("in the", "preposition.time"), ("in the", "preposition.time"),
            ("—", None), ("in the", "preposition.time"), ("—", None)]
time_hints = [
    H("Monday and Wednesday are days of the week.", "Monday и Wednesday — дни недели.", "*Monday* va *Wednesday* — hafta kunlari."),
    H("8 o'clock is an exact clock time.", "8 o'clock — точное время на часах.", "*8 o'clock* — soatdagi aniq vaqt."),
    H("May is a month, with no day number.", "May — месяц, без числа.", "*May* — oy, kun raqamisiz."),
    H("The morning is a part of the day.", "The morning — часть дня.", "*The morning* — kunning bir qismi."),
    H("5 May is a date: a month with a day number.", "5 May — дата: месяц с числом.", "*5 May* — sana, yaʼni kun raqami bor oy."),
    H("Night is an exception: it does not go like the morning or the evening.",
      "Night — исключение: не так, как the morning или the evening.",
      "*Night* — istisno: u *the morning* yoki *the evening* kabi ishlatilmaydi."),
]
for i in range(6):
    p("preposition-time", i, add=[time_add[i]], hint=time_hints[i])
gapw("preposition-time", 6, "It is very hot in Uzbekistan ___ summer.", ["in", "during"],
     H("Summer is a season.", "Summer — время года.", "*Summer* — fasl."))
gapw("preposition-time", 7, "I always visit my grandparents ___ Sunday.", None,
     H("Sunday is a day of the week.", "Sunday — день недели.", "*Sunday* — hafta kuni."))
gapw("preposition-time", 8, "My older sister finished school ___ 2026.", None,
     H("2026 is a year.", "2026 — это год.", "*2026* — yil."))
gapw("preposition-time", 9, "The morning train to Samarkand leaves ___ 7:30.", None,
     H("7:30 is an exact clock time.", "7:30 — точное время на часах.", "*7:30* — soatdagi aniq vaqt."))
gapw("preposition-time", 10, "The big market near our house is closed ___ Mondays.", None,
     H("Mondays are days of the week.", "Mondays — дни недели.", "*Mondays* — hafta kunlari."),
     H("Days of the week take on: The big market near our house is closed on Mondays.",
       "С днями недели ставится *on*: *The big market near our house is closed on Mondays.*",
       "Hafta kunlari bilan *on* ishlatiladi: *The big market near our house is closed on Mondays.*"))
gapw("preposition-time", 11, "Timur does his English homework ___ the evening.", ["in", "during"],
     H("The evening is a part of the day.", "The evening — часть дня.", "*The evening* — kunning bir qismi."))
p("adverb-frequency", 0, add=[("always late", "be.drop-copula")], hint=H_FREQ_BE("always"))
p("adverb-frequency", 1, add=[("Lola walks always", "adverb.frequency-wrong-verb-position")], hint=H_FREQ_VERB("always"))
p("adverb-frequency", 2, add=[("never drinks", "present.overuse-third-person-s")], hint=H_NEVER)
p("adverb-frequency", 3, add=[("often full", "be.drop-copula")], hint=H_FREQ_BE("often"))
p("adverb-frequency", 4, add=[("never go", "present.third-person-s")], hint=H(
    "Never is already negative. And what does the verb need after My little sister?",
    "Never уже отрицательное. А что нужно глаголу после My little sister?",
    "*never* allaqachon inkor maʼnosida. *My little sister* dan keyin feʼlga nima kerak?"))
p("adverb-frequency", 5, add=[("sometimes plays", "present.overuse-third-person-s")], hint=H_FREQ_VERB("sometimes"))
p("adverb-frequency", 6, hint=H(
    "Where does always go with a main verb, and what does walk need after She?",
    "Где стоит always при основном глаголе и что нужно walk после She?",
    "Asosiy feʼl bilan *always* qayerda turadi va *She* dan keyin *walk* ga nima kerak?"))
p("adverb-frequency", 7, hint=H_FREQ_BE("always"))
p("adverb-frequency", 8, hint=H_NEVER)
p("adverb-frequency", 9, hint=H_FREQ_BE("never"))
p("adverb-frequency", 10, hint=H(
    "Never is already negative. What does the verb need after Timur?",
    "Never уже отрицательное. Что нужно глаголу после Timur?",
    "*never* allaqachon inkor maʼnosida. *Timur* dan keyin feʼlga nima kerak?"))
p("adverb-frequency", 11, hint=H_FREQ_BE("usually"))

# --- batch 9 --------------------------------------------------------------
p("some-any", 0, add=[("much", "quantifier.much-many")], hint=H(
    "Is this sentence affirmative, negative or a question?",
    "Это утверждение, отрицание или вопрос?",
    "Bu boʻlishli gapmi, boʻlishsizmi yoki savolmi?"))
p("some-any", 1, add=[("many", "quantifier.much-many")], hint=H_SENT("don't"))
p("some-any", 2, add=[("much", "quantifier.much-many")], hint=H_ORDQ)
p("some-any", 3, add=[("many", "quantifier.much-many")], hint=H(
    "Would you like...? is an offer, not an ordinary question.",
    "Would you like...? — это предложение-угощение, а не обычный вопрос.",
    "*Would you like...?* — oddiy savol emas, taklif."))
p("some-any", 4, add=[("many", "quantifier.much-many")], hint=H(
    "Can I have...? is a request, not an ordinary question.",
    "Can I have...? — это просьба, а не обычный вопрос.",
    "*Can I have...?* — oddiy savol emas, iltimos."))
p("some-any", 5, add=[("many", "quantifier.much-many")], hint=H_SENT("isn't"))
# Gaps: the bracket always says some and the sentence is negative or an
# ordinary question, so a learner who copies the bracket is wrong.
SA_EW_NEG = [("some", "quantifier.some-in-negative-or-question"), ("a", "quantifier.a-instead-of-some-any")]
def sa(i, stim, fam, hint, why=None, diff=None):
    d = dict(stimulus=stim, answer="any", accepted=["any"], ew=SA_EW_NEG, hint=hint, family=fam)
    if why: d["why"] = why
    if diff: d["difficulty"] = diff
    P[("some-any", i)] = d
WHYQ = lambda s: H(f"In an ordinary question, some changes to any: {s}",
                   f"В обычном вопросе *some* меняется на *any*: *{s}*",
                   f"Oddiy savolda *some* oʻrniga *any* keladi: *{s}*")
WHYN = lambda s, cue: H(f"In a negative sentence ({cue}), some changes to any: {s}",
                        f"В отрицании (*{cue}*) *some* меняется на *any*: *{s}*",
                        f"Boʻlishsiz gapda (*{cue}*) *some* oʻrniga *any* keladi: *{s}*")
sa(6, "Lola doesn't have ___ (some) colorful pencils in her bag.", "some-any.negative", H_SENT("doesn't"),
   WHYN("Lola doesn't have any colorful pencils in her bag.", "doesn't have"))
sa(7, "We don't have ___ (some) English lessons on Sunday.", "some-any.negative", H_SENT("don't"),
   WHYN("We don't have any English lessons on Sunday.", "don't have"))
sa(8, "Do you have ___ (some) brothers or sisters?", "some-any.question", H_ORDQ,
   WHYQ("Do you have any brothers or sisters?"))
sa(9, "Are there ___ (some) buses to Samarkand at night?", "some-any.question", H_ORDQ,
   WHYQ("Are there any buses to Samarkand at night?"))
sa(10, "Is there ___ (some) bread on the kitchen table?", "some-any.question", H_ORDQ,
   WHYQ("Is there any bread on the kitchen table?"), diff=3)
sa(11, "Timur doesn't need ___ (some) help with his homework.", "some-any.negative", H_SENT("doesn't need"),
   WHYN("Timur doesn't need any help with his homework.", "doesn't need"))
# Choice: whole phrases, so the noun's number is part of the decision and
# every option is a real learner error.
MM = "quantifier.much-many"
p("much-many", 0, stimulus="How ___ do you have?", answer="many brothers and sisters",
  opts=[("much brothers and sisters", MM), ("many brother and sister", "noun.singular-after-number"),
        ("much brother and sister", MM)], hint=H_COUNT("brothers and sisters"))
p("much-many", 1, stimulus="How ___ do you drink every day?", answer="much water",
  opts=[("many water", MM), ("many waters", "noun.plural-uncountable"), ("a water", "quantifier.a-instead-of-much-many")],
  hint=H_COUNT("water"))
p("much-many", 2, stimulus="Hurry up! We don't have ___ before the lesson starts.", answer="much time",
  opts=[("many time", MM), ("much times", "noun.plural-uncountable"), ("a time", "quantifier.a-instead-of-much-many")],
  hint=H("Here time means minutes in general. Can you count it like that?",
         "Здесь time — время вообще. Можно ли его посчитать?",
         "Bu yerda *time* — umuman vaqt. Uni sanash mumkinmi?"))
p("much-many", 3, stimulus="There aren't ___ in the library on Sunday.", answer="many students",
  opts=[("much students", MM), ("many student", "noun.singular-after-number"), ("much student", MM)],
  hint=H_COUNT("students"))
p("much-many", 4, stimulus="How ___ do you need for this English dictionary?", answer="much money",
  opts=[("many money", MM), ("many moneys", "noun.plural-uncountable"), ("a money", "quantifier.a-instead-of-much-many")],
  hint=H("In English, can you say one money, two moneys?",
         "Можно ли по-английски сказать one money, two moneys?",
         "Inglizchada *one money, two moneys* deyish mumkinmi?"))
p("much-many", 5, stimulus="Are there ___ in the park near your house?", answer="many tall trees",
  opts=[("much tall trees", MM), ("many tall tree", "noun.singular-after-number"),
        ("a tall trees", "quantifier.a-instead-of-much-many")], hint=H_COUNT("tall trees"))
# Gaps: How ___ with no list; the noun decides.
MM_EW = lambda ans: [("much" if ans == "many" else "many", MM), ("a", "quantifier.a-instead-of-much-many")]
def mm(i, stim, ans, noun, why=None):
    d = dict(stimulus=stim, answer=ans, accepted=[ans], ew=MM_EW(ans), hint=H_COUNT(noun),
             instruction=GW, family="much-many.how-question")
    if why: d["why"] = why
    P[("much-many", i)] = d
WHYM = lambda ans, s, cnt: H(
    (f"{'Plural countable' if cnt else 'Uncountable'} noun, so {ans}: {s}"),
    (f"{'Исчисляемое во множественном числе' if cnt else 'Неисчисляемое'} — значит *{ans}*: *{s}*"),
    (f"{'Koʻplikdagi sanaladigan' if cnt else 'Sanalmaydigan'} ot, shuning uchun *{ans}*: *{s}*"))
mm(6, "How ___ English books are on your desk?", "many", "English books")
mm(7, "How ___ sugar do you put in your tea?", "much", "sugar")
mm(8, "How ___ milk is left in the fridge?", "much", "milk",
   WHYM("much", "How much milk is left in the fridge?", False))
mm(9, "How ___ free days does Lola have this month?", "many", "free days",
   WHYM("many", "How many free days does Lola have this month?", True))
mm(10, "How ___ homework does your teacher give you?", "much", "homework")
mm(11, "How ___ people work at your father's office?", "many", "people")
QW_EN = "a place, a time, a person or a thing"
QW_RU = "место, время, человека или предмет"
QW_UZ = "joy, vaqt, odam yoki narsani"
p("question-words", 0, add=[("What", "question.wrong-wh-word")], hint=H_WH("In Tashkent", QW_EN, QW_RU, QW_UZ))
p("question-words", 1, add=[("When", "question.wrong-wh-word")], hint=H_WH("She is our English teacher", QW_EN, QW_RU, QW_UZ))
p("question-words", 2, add=[("Who", "question.wrong-wh-word")], hint=H_WH("At 8:30 in the morning", QW_EN, QW_RU, QW_UZ))
p("question-words", 3, add=[("Where", "question.wrong-wh-word")],
  hint=H_WH("Because it is very cold outside", "a reason, a way or a thing", "причину, способ или предмет", "sabab, usul yoki narsani"))
p("question-words", 4, add=[("How you go", "question.word-order")], hint=H(
    "What does By bus tell you? And in a question, where does do go?",
    "Что сообщает ответ By bus? И где в вопросе стоит do?",
    "*By bus* nimani bildiradi? Savolda *do* qayerda turadi?"))
p("question-words", 5, add=[("What Lola has", "question.word-order")], hint=H(
    "Are books and a pen things or people? And in a question, where does does go?",
    "Книги и ручка — предметы или люди? И где в вопросе стоит does?",
    "Kitoblar va ruchka — narsami yoki odammi? Savolda *does* qayerda turadi?"))
QW_EN2 = "a place, a time, a person, a thing, a reason or a way"
QW_RU2 = "место, время, человека, предмет, причину или способ"
QW_UZ2 = "joy, vaqt, odam, narsa, sabab yoki usulni"
for i, (stim, ans) in enumerate([("___ is in that white box? — Five red apples.", "Five red apples"),
                                 ("___ are my keys? — On the kitchen table.", "On the kitchen table"),
                                 ("___ do you visit your grandparents? — On Sunday.", "On Sunday"),
                                 ("___ does Timur travel to Samarkand? — By train.", "By train"),
                                 ("___ is the shop closed today? — Because it is Sunday.", "Because it is Sunday")], start=6):
    gapw("question-words", i, stim, None, H_WH(ans, QW_EN2, QW_RU2, QW_UZ2))
p("question-words", 11, hint=H(
    "Which helper goes before your aunt in a question, and what form does live take after it?",
    "Какой вспомогательный глагол стоит перед your aunt в вопросе и какая форма live после него?",
    "Savolda *your aunt* dan oldin qaysi yordamchi feʼl keladi va undan keyin *live* qaysi shaklda boʻladi?"))

p("possessive-adjectives", 2, add=[("hers", "possessive.plural-s-on-adjective")], hint=H(
    "Whose brother is it? Look at the owner, not at the word brother.",
    "Чей это брат? Смотрите на владельца, а не на слово brother.",
    "Bu kimning akasi? *brother* soʻziga emas, egasiga qarang."))
p("possessive-s", 7, hint=H("Whose mother is it? How does English show who owns something?",
                            "Чья это мама? Как в английском показать, кому что-то принадлежит?",
                            "Bu kimning onasi? Ingliz tilida biror narsa kimga tegishli ekanini qanday koʻrsatiladi?"))
p("preposition-place", 0, add=[("into", None)], hint=H(
    "Is a table a box you put things into, or a surface?",
    "Стол — это коробка, в которую кладут вещи, или поверхность?",
    "Stol — ichiga narsa solinadigan qutimi yoki sirtmi?"))
p("preposition-place", 2, add=[("into", None)], hint=H(
    "Is a wall a box you put things into, or a surface?",
    "Стена — это коробка, в которую кладут вещи, или поверхность?",
    "Devor — ichiga narsa solinadigan qutimi yoki sirtmi?"))


def apply(path):
    data = json.load(open(path))
    used = 0
    for t in data:
        for i, k in enumerate(t["tasks"]):
            d = P.get((t["group"], i))
            if not d:
                continue
            used += 1
            if "stimulus" in d: k["stimulus"] = d["stimulus"]
            if "answer" in d: k["answer"] = d["answer"]
            if "family" in d: k["family"] = d["family"]
            if "difficulty" in d: k["difficulty"] = d["difficulty"]
            if "instruction" in d: k["instruction"] = d["instruction"]
            if d.get("hint"): k["hint"] = d["hint"]
            if d.get("why"): k["why"] = d["why"]
            for a, b in d.get("why_replace", []):
                k["why"] = {L: v.replace(a, b) for L, v in k["why"].items()}
            if k["type"] == "choice":
                if "opts" in d:
                    k["options"] = [{"text": x, "misconception": M(m)} for x, m in d["opts"]]
                for x, m in d.get("add", []):
                    k["options"].append({"text": x, "misconception": M(m)})
            else:
                assert "add" not in d and "opts" not in d, (t["group"], i)
                if "accepted" in d: k["accepted"] = d["accepted"]
                elif "stimulus" in d and "answer" in d: k["accepted"] = [d["answer"]]
                if "ew" in d:
                    k["expected_wrong"] = [{"pattern": x, "misconception": M(m)} for x, m in d["ew"]]
    json.dump(data, open(path, "w"), ensure_ascii=False, indent=1)
    return used

total = 0
for f in sorted(glob.glob(sys.argv[1] + "/batch*.json")):
    total += apply(f)
print("patched", total, "of", len(P))
