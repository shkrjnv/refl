import { describe, expect, it } from "vitest";

import {
  baseForms,
  pronunciationOf,
  recordingOf,
  ReferenceDictionary,
  shardName,
} from "./dictionary";

const FILES: Record<string, unknown> = {
  go: {
    go: {
      word: "go",
      senses: [
        { pos: "noun", def: "a try" },
        { pos: "verb", def: "move" },
      ],
    },
  },
  re: {
    record: {
      word: "record",
      senses: [
        { pos: "noun", def: "a list" },
        { pos: "verb", def: "write down" },
      ],
      say: [
        { ipa: "N", audio: "words/record", pos: ["noun"], only: true },
        { ipa: "V", audio: "words/record-2", pos: ["verb"], only: true },
      ],
    },
  },
  th: { the: { word: "the", say: [{ audio: "words/the", pos: ["det"] }] } },
  we: { went: { of: [["go", "verb"]] } },
  st: {
    stop: { word: "stop", senses: [{ pos: "verb", def: "come to a halt" }] },
  },
  bu: {
    build: { word: "build", senses: [{ pos: "verb", def: "make" }] },
    building: { word: "building", senses: [{ pos: "noun", def: "a house" }] },
  },
};

function dictionary() {
  const urls: string[] = [];
  let down = false;
  const load = async (url: string) => {
    urls.push(url);
    if (down) {
      throw new TypeError("offline");
    }
    const body = FILES[url.replace("/reference/", "").replace(".json", "")];
    return body
      ? new Response(JSON.stringify(body), {
          headers: { "content-type": "application/json" },
        })
      : new Response("", { status: 404 });
  };
  return {
    urls,
    setDown: (value: boolean) => {
      down = value;
    },
    lookup: async (word: string) =>
      (await new ReferenceDictionary(load).lookup(word)).map((e) => e.word),
    open: new ReferenceDictionary(load),
  };
}

describe("reference dictionary", () => {
  it("names a file by the first two characters", () => {
    expect(["go", "i", "'em", "élan", "3d"].map(shardName)).toEqual([
      "go",
      "i_",
      "_e",
      "_l",
      "3d",
    ]);
  });

  it("finds irregular and regular forms, and a word of its own first", async () => {
    const { lookup } = dictionary();
    expect(await lookup("Went")).toEqual(["go"]);
    expect(await lookup("stopped,")).toEqual(["stop"]);
    expect(await lookup("building")).toEqual(["building", "build"]);
    expect(await lookup("zzz")).toEqual([]);
    expect(await lookup("…")).toEqual([]);
    const bases = (word: string) => baseForms(word).map(([base]) => base);
    expect(bases("cities")).toContain("city");
    expect(bases("making")).toContain("make");
    expect(baseForms("is")).toEqual([]);
  });

  it("shows a form only the part of speech it belongs to", async () => {
    const [go] = await dictionary().open.lookup("went");
    expect(go?.senses.map((sense) => sense.pos)).toEqual(["verb"]);
    const [own] = await dictionary().open.lookup("go");
    expect(own?.senses).toHaveLength(2);
  });

  it("gives a meaning its own sound", async () => {
    const { open } = dictionary();
    const [record] = await open.lookup("record");
    expect(pronunciationOf(record!, "verb")?.audio).toBe("words/record-2");
    expect(pronunciationOf(record!, "adj")).toBeUndefined();
    const [form] = await open.lookup("recorded");
    expect(form?.say.map((say) => say.audio)).toEqual(["words/record-2"]);
    // A recorded word without a definition is found by itself.
    const [the] = await open.lookup("the");
    expect(the?.senses).toEqual([]);
    expect(pronunciationOf(the!, "adv")?.audio).toBe("words/the");
  });

  it("finds the sound of a typed word when there is only one", async () => {
    const { open, setDown } = dictionary();
    expect((await recordingOf(" The ", open))?.audio).toBe("words/the");
    expect(await recordingOf("record", open)).toBeUndefined();
    expect(await recordingOf("recorded", open)).toBeUndefined();
    setDown(true);
    expect(await recordingOf("stop", open)).toBeUndefined();
  });

  it("does not take a built-in property for a word", async () => {
    expect(await dictionary().lookup("constructor")).toEqual([]);
  });

  it("loads a file once, and again after a failure", async () => {
    const { open, urls, setDown } = dictionary();
    setDown(true);
    await expect(open.lookup("go")).rejects.toThrow("offline");
    setDown(false);
    expect(await open.lookup("go")).toHaveLength(1);
    expect(await open.lookup("go")).toHaveLength(1);
    expect(urls).toEqual(["/reference/go.json", "/reference/go.json"]);
  });
});
