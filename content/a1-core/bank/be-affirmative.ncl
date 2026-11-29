# Bank: be (am/is/are), affirmative. Reference file for the bank format:
# misconceptions, their micro-explanations and live tasks of one KC.
# Tasks are shown after review group `a1-be-affirmative` is reviewed in ru
# and en; misconceptions and explanations after their own review.
let b = import "../lib/build.ncl" in
let k = b.kc in
let m = b.mis in
let g = "be-affirmative" in
# A misconception new in the bank: its id, record and micro-explanations.
let wrong_person = "en.mis.be.wrong-person" in
let micro = fun name lang_code text =>
  {
    id = "expl.a1.mis.%{name}.short.%{lang_code}",
    target = { kind = "misconception", id = wrong_person },
    depth = "short",
    lang = lang_code,
    body = text,
    review = { status = "draft" },
  }
in
let hint_who = {
  en = "Who is it about: I, he/she/it, or you/we/they?",
  ru = "О ком речь: I, he/she/it или you/we/they?",
  uz = "Kim haqida: I, he/she/it yoki you/we/they?",
} in
{
  misconceptions = [
    {
      id = wrong_person,
      title = {
        uz = "be ning shakli egaga mos emas",
        ru = "Форма be не по подлежащему",
        en = "be does not match the subject",
      },
      affects = [k.be_affirmative],
      origin = "l1-transfer",
      l1 = { uz = true, ru = true },
      prior = { uz = 0.45, ru = 0.40 },
      remedy = k.be_affirmative,
    },
  ],
  explanations = [
    micro "be-wrong-person" "en" "The form of be follows the subject: *I am*, *he is*, *they are*. Find the subject first, then choose the form.",
    micro "be-wrong-person" "ru" "Форма be зависит от подлежащего: *I am*, *he is*, *they are*. Сначала найдите подлежащее, потом выберите форму.",
    micro "be-wrong-person" "uz" "be ning shakli egaga bogʻliq: *I am*, *he is*, *they are*. Avval egani toping, keyin shaklni tanlang.",
  ],
  items = [
    b.bank_task "choice" {
      group = g, family = "be-aff.pick", n = 1, kc = k.be_affirmative, difficulty = 1,
      stimulus = "My brother ___ a doctor.",
      answer = "is",
      options = [
        { text = "are", misconception = wrong_person },
        { text = "—", misconception = m.drop_copula },
      ],
      hint = hint_who,
      why = {
        en = "My brother is he, and he takes is: My brother is a doctor.",
        ru = "My brother — это he, а с he — is: My brother is a doctor.",
        uz = "My brother — bu he, he bilan is: My brother is a doctor.",
      },
    },
    b.bank_task "gap_fill" {
      group = g, family = "be-aff.type", n = 1, kc = k.be_affirmative, difficulty = 2,
      stimulus = "We ___ (be) late again.",
      answer = "are",
      accepted = ["are", "'re"],
      expected_wrong = [
        { pattern = "is", misconception = wrong_person },
        { pattern = "am", misconception = wrong_person },
      ],
      hint = hint_who,
      why = {
        en = "With we use are: We are late again.",
        ru = "С we — are: We are late again.",
        uz = "We bilan are: We are late again.",
      },
    },
  ],
}
