# CEFR A1 core: short explanations for be, there is/are and the present simple.
let s = import "../lib/schema.ncl" in
let ids = import "lib/ids.ncl" in
let expl = fun kc_id name lang_code text ex_a ex_b =>
  {
    id = "expl.a1.%{name}.short.%{lang_code}",
    target = { kind = "kc", id = kc_id },
    depth = "short",
    lang = lang_code,
    body = text,
    examples = [{ text = ex_a }, { text = ex_b }],
    review = { status = "draft" },
  }
in
{
  explanations = [
    expl ids.kc.be_affirmative "be-affirmative" "en"
      "I am a teacher. She is at home. They are happy. Use am with I, is with he/she/it, are with you/we/they."
      "We are ready." "It is cold.",
    expl ids.kc.be_affirmative "be-affirmative" "ru"
      "*I am a teacher. She is at home. They are happy.* С I — am, с he/she/it — is, с you/we/they — are."
      "We are ready." "It is cold.",
    expl ids.kc.be_affirmative "be-affirmative" "uz"
      "*I am a teacher. She is at home. They are happy.* I bilan am, he/she/it bilan is, you/we/they bilan are ishlatiladi."
      "We are ready." "It is cold.",

    expl ids.kc.be_negative "be-negative" "en"
      "I am not tired. He isn't at work. They aren't late. Put not after am/is/are."
      "She is not here." "We aren't ready.",
    expl ids.kc.be_negative "be-negative" "ru"
      "*I am not tired. He isn't at work. They aren't late.* not ставится после am/is/are."
      "She is not here." "We aren't ready.",
    expl ids.kc.be_negative "be-negative" "uz"
      "*I am not tired. He isn't at work. They aren't late.* not am/is/are dan keyin turadi."
      "She is not here." "We aren't ready.",

    expl ids.kc.be_questions "be-questions" "en"
      "Are you ready? Is she at home? Put am/is/are before the subject and answer with the same form."
      "Is he your brother?" "Are they at school?",
    expl ids.kc.be_questions "be-questions" "ru"
      "*Are you ready? Is she at home?* am/is/are ставится перед подлежащим, а ответ повторяет ту же форму."
      "Is he your brother?" "Are they at school?",
    expl ids.kc.be_questions "be-questions" "uz"
      "*Are you ready? Is she at home?* am/is/are egadan oldin turadi, javobda ham shu shakl qaytariladi."
      "Is he your brother?" "Are they at school?",

    expl ids.kc.there_is_are "there-is-are" "en"
      "There is a cat on the sofa. There are two cats in the garden. Use is with one thing, are with many."
      "There is a shop near my house." "There are five books on the table.",
    expl ids.kc.there_is_are "there-is-are" "ru"
      "*There is a cat on the sofa. There are two cats in the garden.* С одним предметом — there is, с несколькими — there are."
      "There is a shop near my house." "There are five books on the table.",
    expl ids.kc.there_is_are "there-is-are" "uz"
      "*There is a cat on the sofa. There are two cats in the garden.* Bitta narsa bilan there is, bir nechta bilan there are ishlatiladi."
      "There is a shop near my house." "There are five books on the table.",

    expl ids.kc.present_affirmative "present-affirmative" "en"
      "I work in a school. They live in Samarkand. With I/you/we/they the verb has no ending."
      "We play football on Sunday." "You speak English well.",
    expl ids.kc.present_affirmative "present-affirmative" "ru"
      "*I work in a school. They live in Samarkand.* С I/you/we/they у глагола нет окончания."
      "We play football on Sunday." "You speak English well.",
    expl ids.kc.present_affirmative "present-affirmative" "uz"
      "*I work in a school. They live in Samarkand.* I/you/we/they bilan feʼlga qoʻshimcha qoʻshilmaydi."
      "We play football on Sunday." "You speak English well.",

    expl ids.kc.present_third_person "present-third-person" "en"
      "He works in a bank. She goes to school. With he/she/it add -s, or -es after ch, sh, s, x and o."
      "My sister watches films." "It rains a lot here.",
    expl ids.kc.present_third_person "present-third-person" "ru"
      "*He works in a bank. She goes to school.* С he/she/it к глаголу добавляется -s, а после ch, sh, s, x и o — -es."
      "My sister watches films." "It rains a lot here.",
    expl ids.kc.present_third_person "present-third-person" "uz"
      "*He works in a bank. She goes to school.* he/she/it bilan feʼlga -s qoʻshiladi, ch, sh, s, x va o dan keyin esa -es qoʻshiladi."
      "My sister watches films." "It rains a lot here.",

    expl ids.kc.present_negative "present-negative" "en"
      "I don't like coffee. She doesn't live here. Use don't with I/you/we/they, doesn't with he/she/it, then the base verb."
      "They don't work on Sunday." "He doesn't speak Russian.",
    expl ids.kc.present_negative "present-negative" "ru"
      "*I don't like coffee. She doesn't live here.* С I/you/we/they — don't, с he/she/it — doesn't, дальше глагол в начальной форме."
      "They don't work on Sunday." "He doesn't speak Russian.",
    expl ids.kc.present_negative "present-negative" "uz"
      "*I don't like coffee. She doesn't live here.* I/you/we/they bilan don't, he/she/it bilan doesn't, keyin feʼlning asosiy shakli."
      "They don't work on Sunday." "He doesn't speak Russian.",

    expl ids.kc.present_questions "present-questions" "en"
      "Do you like tea? Does she work here? Start with Do/Does, then the subject, then the base verb."
      "Do they live in Tashkent?" "Does he play tennis?",
    expl ids.kc.present_questions "present-questions" "ru"
      "*Do you like tea? Does she work here?* Сначала Do/Does, потом подлежащее, потом глагол в начальной форме."
      "Do they live in Tashkent?" "Does he play tennis?",
    expl ids.kc.present_questions "present-questions" "uz"
      "*Do you like tea? Does she work here?* Avval Do/Does, keyin ega, keyin feʼlning asosiy shakli keladi."
      "Do they live in Tashkent?" "Does he play tennis?",
  ],
} | s.File
