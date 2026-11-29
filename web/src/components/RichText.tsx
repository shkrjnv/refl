import type { ReactNode } from "react";

// Explanation markup, as the content writes it (docs/02, «Объяснение»):
//   *…*    an English fragment inside native-language text
//   **…**  the key part: the form the rule is about, inside or outside *…*
// An English fragment right after "not / не / а не / вместо / instead of",
// or right before Uzbek "emas", is the wrong form of a contrast
// ("*some advice*, а не *an advice*"): it is shown as wrong, not as a model.

interface Segment {
  text: string;
  em: boolean;
  strong: boolean;
}

/** Splits `text` by `*` and `**` into segments with their marks. `***`
 *  opens or closes both. `null` when the marks do not balance: the text is
 *  then shown as written. */
export function segments(text: string): Segment[] | null {
  const out: Segment[] = [];
  let em = false;
  let strong = false;
  let buf = "";
  const flush = () => {
    if (buf.length > 0) {
      out.push({ text: buf, em, strong });
      buf = "";
    }
  };
  for (let i = 0; i < text.length; ) {
    if (text.startsWith("**", i)) {
      flush();
      strong = !strong;
      i += 2;
    } else if (text[i] === "*") {
      flush();
      em = !em;
      i += 1;
    } else {
      buf += text[i];
      i += 1;
    }
  }
  flush();
  return em || strong ? null : out;
}

const BEFORE_WRONG = /(?:\bnot|\binstead of|(?:^|[\s(«"])(?:а не|не|вместо))\s*$/i;
const AFTER_WRONG = /^\s*emas\b/i;

/** Runs of English (`*…*`) and plain text, in order. */
interface Run {
  english: boolean;
  parts: Segment[];
}

function runs(segs: Segment[]): Run[] {
  const out: Run[] = [];
  for (const s of segs) {
    const last = out[out.length - 1];
    if (last && last.english === s.em) {
      last.parts.push(s);
    } else {
      out.push({ english: s.em, parts: [s] });
    }
  }
  return out;
}

const plain = (run: Run | undefined) =>
  run && !run.english ? run.parts.map((p) => p.text).join("") : "";

function inline(text: string): ReactNode[] {
  const segs = segments(text);
  if (!segs) {
    return [text];
  }
  const all = runs(segs);
  return all.map((run, r) => {
    const children = run.parts.map((p, n) =>
      p.strong ? (
        <mark key={n} className="rt-key">
          {p.text}
        </mark>
      ) : (
        p.text
      ),
    );
    if (!run.english) {
      return <span key={r}>{children}</span>;
    }
    const wrong =
      BEFORE_WRONG.test(plain(all[r - 1])) || AFTER_WRONG.test(plain(all[r + 1]));
    return (
      <span
        key={r}
        lang="en"
        className={wrong ? "rt-en rt-wrong" : "rt-en"}
        data-wrong={wrong ? "" : undefined}
      >
        {children}
      </span>
    );
  });
}

export function RichText({ text }: { text: string }) {
  return <>{inline(text)}</>;
}
