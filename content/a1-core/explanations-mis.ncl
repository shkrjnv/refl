# CEFR A1 core: micro-explanations for the L1 misconceptions.
# Shown right after an error; one correction and one reason, at most two
# sentences (docs/02, «Заблуждение»).
let s = import "../lib/schema.ncl" in
let ids = import "lib/ids.ncl" in
let micro = fun mis_id name lang_code text =>
  {
    id = "expl.a1.mis.%{name}.short.%{lang_code}",
    target = { kind = "misconception", id = mis_id },
    depth = "short",
    lang = lang_code,
    body = text,
    review = { status = "draft" },
  }
in
{
  explanations = [
    micro ids.mis.drop_copula "drop-copula" "en"
      "English needs be: not *He a student*, but *He is a student*. Russian and Uzbek can leave it out, English cannot.",
    micro ids.mis.drop_copula "drop-copula" "ru"
      "В английском нужен *be*: не *He a student*, а *He is a student*. В русском связка «быть» в настоящем времени опускается, в английском — нет.",
    micro ids.mis.drop_copula "drop-copula" "uz"
      "Inglizchada be kerak: *He a student* emas, *He is a student*. Oʻzbekchada feʼl tushib qolishi mumkin, inglizchada yoʻq.",

    micro ids.mis.am_agree "am-agree" "en"
      "Agree is a verb, so it does not need am: *I agree*, not *I am agree*. Russian says «я согласен», but English uses one verb.",
    micro ids.mis.am_agree "am-agree" "ru"
      "*Agree* — глагол, поэтому *am* не нужен: *I agree*, а не *I am agree*. По-русски «я согласен», по-английски — один глагол.",
    micro ids.mis.am_agree "am-agree" "uz"
      "Agree — feʼl, shuning uchun am kerak emas: *I agree*, *I am agree* emas. Oʻzbekchada «roziman» deymiz, lekin inglizchada *agree* feʼlining oʻzi yetarli.",

    micro ids.mis.drop_subject "drop-subject" "en"
      "English needs the subject pronoun: *She is my sister*, not *Is my sister*. The verb cannot stand alone like in Russian or Uzbek.",
    micro ids.mis.drop_subject "drop-subject" "ru"
      "В английском нужно подлежащее-местоимение: *She is my sister*, а не *Is my sister*. Глагол не стоит один, как в русском.",
    micro ids.mis.drop_subject "drop-subject" "uz"
      "Inglizchada ega olmoshi kerak: *She is my sister*, *Is my sister* emas. Oʻzbekchada ega tushib qolishi mumkin, inglizchada yoʻq.",

    micro ids.mis.third_person_s "third-person-s" "en"
      "With *he*, *she*, *it* the verb takes *-s* (or *-es*): *He works*, not *He work*; *She goes*, not *She go*.",
    micro ids.mis.third_person_s "third-person-s" "ru"
      "С *he*, *she*, *it* у глагола появляется *-s* (или *-es*): *He works*, а не *He work*; *She goes*, а не *She go*.",
    micro ids.mis.third_person_s "third-person-s" "uz"
      "*he*, *she*, *it* bilan feʼlga *-s* (yoki *-es*) qoʻshiladi: *He work* emas, *He works*; *She go* emas, *She goes*.",

    micro ids.mis.no_do "no-do" "en"
      "With action verbs in the present simple, questions and negatives need do/does: *Does he work?*, *He doesn't work*. Without do/does, these questions and negatives are wrong.",
    micro ids.mis.no_do "no-do" "ru"
      "С глаголами действия в *Present Simple* вопросы и отрицания строятся с *do/does*: *Does he work?*, *He doesn't work*. Без *do/does* такой вопрос или отрицание будет ошибкой.",
    micro ids.mis.no_do "no-do" "uz"
      "Present Simple zamonida harakat feʼllari bilan savol va inkor do/does yordamida tuziladi: *Does he work?*, *He doesn't work*. do/does boʻlmasa, bunday savol va inkor xato boʻladi.",

    micro ids.mis.word_order "word-order" "en"
      "After a question word, the helper (do/does or am/is/are) goes before the subject: *Where do you live?*, *Where is your brother?*, not *Where you live?*, *Where your brother is?*.",
    micro ids.mis.word_order "word-order" "ru"
      "После вопросительного слова вспомогательный глагол (*do/does* или *am/is/are*) стоит перед подлежащим: *Where do you live?*, *Where is your brother?*, а не *Where you live?*, *Where your brother is?*.",
    micro ids.mis.word_order "word-order" "uz"
      "Savol soʻzidan keyin yordamchi feʼl (*do/does* yoki *am/is/are*) egadan oldin turadi: *Where do you live?*, *Where is your brother?* — *Where you live?*, *Where your brother is?* emas.",

    micro ids.mis.time_preposition "time-preposition" "en"
      "Use in for months, years, seasons and parts of the day, on for days and dates, at for clock times and at night: *in July*, *in the morning*, *on Monday*, *at seven*.",
    micro ids.mis.time_preposition "time-preposition" "ru"
      "*In* — месяцы, годы, времена года и части дня, *on* — дни и даты, *at* — время на часах и *at night*: *in July*, *in the morning*, *on Monday*, *at seven*.",
    micro ids.mis.time_preposition "time-preposition" "uz"
      "In — oylar, yillar, fasllar va kun qismlari, on — kunlar va sanalar, at — soat vaqti va *at night*: *in July*, *in the morning*, *on Monday*, *at seven*.",

    micro ids.mis.much_many "much-many" "en"
      "Use many with countable plurals and much with uncountable nouns: *many books*, *much water*.",
    micro ids.mis.much_many "much-many" "ru"
      "*Many* — с исчисляемыми во множественном числе, *much* — с неисчисляемыми: *many books*, *much water*.",
    micro ids.mis.much_many "much-many" "uz"
      "Many — sanaladigan koʻplik bilan, much — sanalmaydigan otlar bilan: *many books*, *much water*.",
  ],
} | s.File
