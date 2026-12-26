# CEFR A2 core, batch 8: conditions (docs/17, «Партия 7»).
let s = import "../lib/schema.ncl" in
{
  kcs = [
    {
      id = "en.gram.conditional.first",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "if it rains, we will stay",
        ru = "if it rains, we will stay",
        en = "if it rains, we will stay",
      },
      level = "B1",
      importance = 0.95,
      rule = "if + present, will + first form: a real possibility in the future. No will after if.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.conditional.second",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "if I had wings, I would fly",
        ru = "if I had wings, I would fly",
        en = "if I had wings, I would fly",
      },
      level = "B1",
      importance = 0.85,
      rule = "if + past, would + first form: something imagined, not true now. The past form doesn't mean the past. were or was after if.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.conditional.wish",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "I wish I knew",
        ru = "I wish I knew",
        en = "I wish I knew",
      },
      level = "B1",
      importance = 0.65,
      rule = "I wish + past form: I'm sorry that it isn't so now. Not present, not would about oneself.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
    {
      id = "en.gram.conditional.unless",
      subject = "en",
      domain = "grammar",
      title = {
        uz = "unless",
        ru = "unless",
        en = "unless",
      },
      level = "B1",
      importance = 0.65,
      rule = "unless = if … not, except if. No not after it, and no will.",
      tags = ["a2-core", "l1-hard-uz", "l1-hard-ru"],
    },
  ],
} | s.File
