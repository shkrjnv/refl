# CEFR A2 core: the bank builder of A1 with ids and review groups of this unit.
let a1 = import "../../a1-core/lib/build.ncl" in
{
  bank_task = fun kind r => a1.bank_task kind (r & { unit = "a2" }),
}
