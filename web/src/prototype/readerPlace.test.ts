// @vitest-environment jsdom

import { beforeEach, describe, expect, it } from "vitest";

import { readPlace, writePlace } from "./readerPlace";

describe("the place in a book", () => {
  beforeEach(() => localStorage.clear());

  it("is kept for each book", () => {
    writePlace("book.a", { chapter: "c2", sentence: "s9" });
    writePlace("book.b", { chapter: "c1", sentence: null });
    expect(readPlace("book.a")).toEqual({ chapter: "c2", sentence: "s9" });
    expect(readPlace("book.b")).toEqual({ chapter: "c1", sentence: null });
    expect(readPlace("book.c")).toBeNull();
  });

  it("survives a damaged record", () => {
    localStorage.setItem("refl.reader.places.v1", "[1");
    expect(readPlace("book.a")).toBeNull();
    writePlace("book.a", { chapter: "c1", sentence: null });
    expect(readPlace("book.a")?.chapter).toBe("c1");
  });
});
