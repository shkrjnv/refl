# CEFR A2 core, batch 9: passive and reported speech (docs/17, «Партия 8»).
let s = import "../lib/schema.ncl" in
{
  kcs = [
    {
      id = "en.gram.passive.basic",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "majhul nisbat: is made, was built",
        ru = "пассив: is made, was built",
        en = "the passive: is made, was built",
      },
      level = "B1",
      importance = 0.95,
      rule = "am / is / are / was / were + third form: what happens to the thing, not who does it. by + person only when it matters.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.passive.modal",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "will be done, can be done",
        ru = "will be done, can be done",
        en = "will be done, can be done",
      },
      level = "B1",
      importance = 0.70,
      rule = "will / can / must / should + be + third form. be never changes here.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.reported.statements",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "he said (that) he was tired",
        ru = "he said (that) he was tired",
        en = "he said (that) he was tired",
      },
      level = "B1",
      importance = 0.85,
      rule = "After said and told the verb steps back: am → was, do → did, will → would, can → could. Persons change too. If it is still true, the present may stay.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.reported.say-tell",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "say va tell",
        ru = "say и tell",
        en = "say and tell",
      },
      level = "B1",
      importance = 0.85,
      rule = "tell + person; say without a person, or say to + person. tell the truth / a story / a lie. tell / ask somebody to do.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.reported.indirect-questions",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "do you know where it is?",
        ru = "do you know where it is?",
        en = "do you know where it is?",
      },
      level = "B1",
      importance = 0.85,
      rule = "After do you know, I don't know, can you tell me, he asked: question word + statement order, no do. Without a question word: if or whether.",
      tags = ["a2-core", "l1-hard-uz"],
    },
  ],
} | s.File
