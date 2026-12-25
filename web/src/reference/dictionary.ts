/**
 * The reference dictionary (docs/16, «Справочник»): Open English WordNet in
 * small files under /reference/, loaded one by one as words are tapped. The
 * service worker keeps the loaded ones for offline use. Nothing here is
 * reviewed by the course author, and the interface says so.
 */

export type ReferencePos = "noun" | "verb" | "adj" | "adv";

const PARTS: readonly string[] = ["noun", "verb", "adj", "adv"];

export function isReferencePos(pos: string): pos is ReferencePos {
  return PARTS.includes(pos);
}

export interface ReferenceSense {
  pos: ReferencePos;
  def: string;
  ex?: string[];
}

/** How a word sounds as the given parts of speech. */
export interface Pronunciation {
  ipa?: string;
  /** Path under /audio/ without the extension. */
  audio: string;
  /** Parts of speech of the word catalogue: more of them than here. */
  pos: string[];
  /** Other parts of speech sound differently. */
  only?: boolean;
  /** Read from the spelling: a rare word that no source transcribes. */
  guess?: boolean;
}

interface ReferenceEntry {
  word?: string;
  senses?: ReferenceSense[];
  say?: Pronunciation[];
  /** The words this is an irregular form of: `went` → the verb `go`. */
  of?: Array<[string, ReferencePos]>;
}

export interface ReferenceWord {
  word: string;
  /** Empty for a word that is only recorded: `the`. */
  senses: ReferenceSense[];
  say: Pronunciation[];
}

/** The recording that goes with a meaning: `record` the noun or the verb. */
export function pronunciationOf(
  word: ReferenceWord,
  pos: string,
): Pronunciation | undefined {
  return (
    word.say.find((say) => say.pos.includes(pos)) ??
    word.say.find((say) => !say.only)
  );
}

type Shard = Record<string, ReferenceEntry>;

/** The file of a word; `tools/word-import/src/reference.rs` has the rule. */
export function shardName(word: string): string {
  const letters = [...word];
  return [0, 1]
    .map((index) => {
      const letter = letters[index] ?? "_";
      return /^[a-z0-9]$/.test(letter) ? letter : "_";
    })
    .join("");
}

const PLURAL: readonly ReferencePos[] = ["noun", "verb"];
const VERB: readonly ReferencePos[] = ["verb"];
const DEGREE: readonly ReferencePos[] = ["adj", "adv"];
/** An ending, what stands in its place in the base word, and the parts of
 * speech that take it. */
const ENDINGS: ReadonlyArray<
  readonly [string, string, readonly ReferencePos[]]
> = [
  ["ies", "y", PLURAL],
  ["es", "", PLURAL],
  ["es", "e", PLURAL],
  ["s", "", PLURAL],
  ["ied", "y", VERB],
  ["ed", "", VERB],
  ["ed", "e", VERB],
  ["ing", "", VERB],
  ["ing", "e", VERB],
  ["ier", "y", DEGREE],
  ["iest", "y", DEGREE],
  ["er", "", DEGREE],
  ["er", "e", DEGREE],
  ["est", "", DEGREE],
  ["est", "e", DEGREE],
];

/** Words a regular form may come from, the longest first: `stopped` →
 * `stoppe`, `stopp`, `stop`. The dictionary decides which of them exist. */
export function baseForms(
  word: string,
): Array<[string, readonly ReferencePos[]]> {
  const found = new Map<string, readonly ReferencePos[]>();
  for (const [ending, replacement, parts] of ENDINGS) {
    const stem = word.slice(0, -ending.length);
    if (!word.endsWith(ending) || stem.length < 2) {
      continue;
    }
    found.set(stem + replacement, parts);
    if (replacement === "" && /([b-df-hj-np-tv-z])\1$/.test(stem)) {
      found.set(stem.slice(0, -1), parts);
    }
  }
  return [...found].sort(([a], [b]) => b.length - a.length);
}

export class ReferenceDictionary {
  readonly #shards = new Map<string, Promise<Shard>>();
  readonly #load: (url: string) => Promise<Response>;

  constructor(load: (url: string) => Promise<Response> = (url) => fetch(url)) {
    this.#load = load;
  }

  /** The entries for a tapped word: its own, and those of the words it is a
   * form of. Empty when the dictionary has none; rejects when a file cannot
   * be loaded, so the caller can tell «no such word» from «no network». */
  async lookup(text: string): Promise<ReferenceWord[]> {
    const word = text
      .toLowerCase()
      .replaceAll("\u2019", "'")
      .replace(/^[^a-z0-9]+|[^a-z0-9]+$/g, "")
      .replace(/'s$/, "");
    if (word === "") {
      return [];
    }
    const out: ReferenceWord[] = [];
    const add = async (
      name: string,
      parts: readonly ReferencePos[] | null,
    ): Promise<boolean> => {
      const entry = await this.#entry(name);
      const senses = (entry?.senses ?? []).filter(
        (sense) => parts === null || parts.includes(sense.pos),
      );
      const say = (entry?.say ?? []).filter(
        (item) =>
          parts === null || item.pos.some((pos) => isReferencePos(pos) && parts.includes(pos)),
      );
      if (senses.length > 0 || (parts === null && say.length > 0)) {
        out.push({ word: entry?.word ?? name, senses, say });
      }
      return senses.length > 0;
    };
    await add(word, null);
    const irregular = (await this.#entry(word))?.of ?? [];
    for (const [name, pos] of irregular) {
      await add(name, [pos]);
    }
    if (irregular.length === 0) {
      for (const [name, parts] of baseForms(word)) {
        if (await add(name, parts)) {
          break;
        }
      }
    }
    return out;
  }

  async #entry(word: string): Promise<ReferenceEntry | null> {
    const shard = await this.#shard(shardName(word));
    return Object.hasOwn(shard, word) ? (shard[word] ?? null) : null;
  }

  #shard(name: string): Promise<Shard> {
    const known = this.#shards.get(name);
    if (known) {
      return known;
    }
    const loading = this.#fetch(name);
    this.#shards.set(name, loading);
    // A failed load is tried again on the next tap.
    loading.catch(() => this.#shards.delete(name));
    return loading;
  }

  async #fetch(name: string): Promise<Shard> {
    const response = await this.#load(`/reference/${name}.json`);
    // No file: no word starts like this. A development server answers with
    // the page instead of 404.
    const type = response.headers.get("content-type") ?? "";
    if (response.status === 404 || (response.ok && type.includes("html"))) {
      return {};
    }
    if (!response.ok) {
      throw new Error(`reference file ${name}: ${response.status}`);
    }
    return (await response.json()) as Shard;
  }
}

export const referenceDictionary = new ReferenceDictionary();

/** The recording of a word typed by hand, when it can sound only one way.
 * No network is no reason to refuse the word, so a failure gives nothing. */
export async function recordingOf(
  lemma: string,
  dictionary: ReferenceDictionary = referenceDictionary,
): Promise<Pronunciation | undefined> {
  try {
    const wanted = lemma.trim().toLowerCase();
    const [own] = await dictionary.lookup(wanted);
    const [say, ...others] = own?.word.toLowerCase() === wanted ? own.say : [];
    return others.length === 0 && !say?.only ? say : undefined;
  } catch {
    return undefined;
  }
}
