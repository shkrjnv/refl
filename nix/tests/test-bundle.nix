# The small bench bundle plus the SCOWL lexicon it references. content/bench
# stores bundles without their sibling lexicon, but import_bundle has a foreign
# key to content_lexicons, so the test pairs the bench bundle with the lexicon
# the real content build produced from the same flake-locked SCOWL.
{
  pkgs,
  content,
}:
let
  lib = pkgs.lib;
  benchBundle = ../../content/bench/v3/bundle.json;
  bench = lib.importJSON benchBundle;
  lexiconVersion = bench.content.lexicon.version;
in
{
  inherit bench;
  bundle = pkgs.runCommand "refl-test-bundle" { } ''
    mkdir -p $out
    cp ${benchBundle} $out/bundle.json
    cp ${content}/lexicon-${lexiconVersion}.txt $out/lexicon-${lexiconVersion}.txt
  '';
}
