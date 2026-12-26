# CEFR A2 core, batch 5: prerequisites (docs/17, «Партия 4»).
let s = import "../lib/schema.ncl" in
let requires = fun src dst => { kind = "requires", from = src, to = dst } in
{
  edges = [
    requires "en.gram.modal.could-ability" "en.gram.can.ability",
    requires "en.gram.modal.could-ability" "en.gram.past-simple.did",
    requires "en.gram.modal.should" "en.gram.can.ability",
    requires "en.gram.modal.have-to" "en.gram.have.possession",
    requires "en.gram.modal.have-to" "en.gram.present-simple.questions",
    requires "en.gram.modal.have-to" "en.gram.past-simple.did",
    requires "en.gram.modal.mustnt-dont-have-to" "en.gram.modal.have-to",
    requires "en.gram.modal.mustnt-dont-have-to" "en.gram.present-simple.negative",
    requires "en.gram.modal.may-might" "en.gram.can.ability",
    requires "en.gram.modal.may-might" "en.gram.be.present-affirmative",
    requires "en.gram.modal.must-cant" "en.gram.modal.have-to",
    requires "en.gram.modal.must-cant" "en.gram.modal.may-might",
    requires "en.gram.modal.polite-requests" "en.gram.can.requests",
    requires "en.gram.modal.polite-requests" "en.gram.modal.could-ability",
  ],
} | s.File
