import { describe, expect, it } from "vitest";

import { baseForms, ReferenceDictionary, shardName } from "./dictionary";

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
