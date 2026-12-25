# CEFR A2 core, batch 3: the future (docs/17, «Партия 2»).
let s = import "../lib/schema.ncl" in
{
  kcs = [
    {
      id = "en.gram.future.going-to",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "be going to: niyat",
        ru = "be going to: намерения",
        en = "be going to: plans",
      },
      level = "A2",
      importance = 0.95,
      rule = "am/is/are + going to + base verb: something already decided, or something we can see coming.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.future.will",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "will: qaror, vaʼda, bashorat",
        ru = "will: решение, обещание, прогноз",
        en = "will: deciding, promising, predicting",
      },
      level = "A2",
      importance = 0.95,
      rule = "will + base verb, the same for every person; negative won't. Decisions made at the moment of speaking, offers, promises, opinions about the future.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.future.will-vs-going-to",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "will yoki going to",
        ru = "will или going to",
        en = "will or going to",
      },
      level = "A2",
      importance = 0.85,
      rule = "will: decided at the moment of speaking. be going to: decided before. For opinions about the future both are possible.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.future.present-continuous",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "I'm meeting her tomorrow: kelishuvlar",
        ru = "I'm meeting her tomorrow: договорённости",
        en = "I'm meeting her tomorrow: arrangements",
      },
      level = "A2",
      importance = 0.85,
      rule = "am/is/are + -ing with a future time: something already arranged, usually with other people. Not for predictions.",
      tags = ["a2-core", "l1-hard-ru"],
    },
    {
      id = "en.gram.future.time-clause",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "when I come, if it rains: will siz",
        ru = "when I come, if it rains: без will",
        en = "when I come, if it rains: no will",
      },
      level = "A2",
      importance = 0.90,
      rule = "After when, before, after, until, as soon as and if we use the present for the future; will stays in the other part.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
  ],
} | s.File
