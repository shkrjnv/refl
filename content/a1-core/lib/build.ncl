# CEFR A1 core: shared builders for the starter bank.
# Every item in this unit is a draft: a person has not reviewed its `why`
# text yet, so it is never shown to a learner (docs/02, «Вычитка и показ»).
let ids = import "ids.ncl" in
let mk_primary = fun id => { kc = id, role = "primary" } in
let mk_item = fun kind r =>
  {
    id = r.id,
    version = if std.record.has_field "version" r then r.version else 1,
    subject = "en",
    family = r.family,
    type = kind,
    instruction = r.instruction,
    difficulty = r.difficulty,
    expected_time = r.expected_time,
    status = "draft",
    stimulus = { text = r.stimulus },
    slots = [r.slot],
  }
in
{
  kc = ids.kc,
  mis = ids.mis,

  primary = mk_primary,
  secondary = fun id => { kc = id, role = "secondary" },

  item = mk_item,

  # One recognition task: the answer plus two wrong options.
  choice_item = fun r =>
    mk_item "choice" {
      id = "a1.%{r.slug}.choice",
      family = "en.a1.%{r.slug}.choice",
      instruction = "instr.choose-option",
      difficulty = r.difficulty,
      expected_time = if std.record.has_field "expected_time" r then r.expected_time else 10,
      stimulus = r.stimulus,
      slot = {
        kcs = [mk_primary r.kc],
        answer = r.answer,
        accepted = [r.answer],
        options = r.options,
        why = r.why,
      },
    },

  # The bank (content/a1-core/bank/): live tasks whose `why` and `hint`
  # wait for a person's review, one review group per KC (`a1-<group>`).
  # A task is shown only after its group is reviewed in ru and en
  # (docs/02, «Вычитка и показ»). `r.family` is the family suffix,
  # `r.n` the task's number in it; together they make the id.
  # `r.unit` is the prefix of ids and review groups, "a1" by default.
  bank_task = fun kind r =>
    let unit = if std.record.has_field "unit" r then r.unit else "a1" in
    let with_options = kind == "choice" || kind == "find_error" in
    let slot_kcs =
      [mk_primary r.kc]
      @ (if std.record.has_field "secondary" r then std.array.map (fun id => { kc = id, role = "secondary" }) r.secondary else [])
    in
    let slot_base = {
      kcs = slot_kcs,
      answer = r.answer,
      accepted = if std.record.has_field "accepted" r then r.accepted else [r.answer],
      hint = r.hint,
      why = r.why,
    }
    in
    {
      id = "%{unit}.%{r.family}.%{std.to_string r.n}",
      version = if std.record.has_field "version" r then r.version else 1,
      subject = "en",
      family = "en.%{unit}.%{r.family}",
      type = kind,
      instruction =
        if std.record.has_field "instruction" r then r.instruction
        else if kind == "choice" then "instr.choose-option"
        else if kind == "find_error" then "instr.find-error"
        else "instr.gap-fill-form",
      difficulty = r.difficulty,
      expected_time =
        if std.record.has_field "expected_time" r then r.expected_time
        else if kind == "choice" then 10
        else 20,
      status = "live",
      review = {},
      review_group = "%{unit}-%{r.group}",
      stimulus = { text = r.stimulus },
      slots = [
        if with_options then
          slot_base & { options = r.options }
        else
          slot_base & { expected_wrong = if std.record.has_field "expected_wrong" r then r.expected_wrong else [] }
      ],
    }
    # Typed answers: don't and do not are the same answer.
    & (if with_options then {} else { contractions = "equivalent" }),

  # One production task: the learner types the form; the error patterns name
  # the misconception the wrong form reveals.
  gap_item = fun r =>
    mk_item "gap_fill" {
      id = "a1.%{r.slug}.gap",
      family = "en.a1.%{r.slug}.gap",
      instruction = if std.record.has_field "instruction" r then r.instruction else "instr.gap-fill-form",
      difficulty = r.difficulty,
      expected_time = if std.record.has_field "expected_time" r then r.expected_time else 20,
      stimulus = r.stimulus,
      slot = {
        kcs = [mk_primary r.kc],
        answer = r.answer,
        accepted = if std.record.has_field "accepted" r then r.accepted else [r.answer],
        expected_wrong = r.expected_wrong,
        why = r.why,
      },
    },
}
