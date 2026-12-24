import { describe, expect, test } from "bun:test";
import type { Channel } from "../src/domain";
import { optionKey, orderChannels, rankSubset } from "../src/ranking";

const channels: readonly Channel[] = [
  { id: 1, slug: "one", title: "Architecture", description: "Buildings", visibility: "public" },
  { id: 2, slug: "two", title: "Writing", description: "Essays", visibility: "private" },
  { id: 3, slug: "three", title: "Interfaces", description: "UI references", visibility: "closed" },
];

describe("orderChannels", () => {
  test("sorts by probability and marks a confident suggestion", () => {
    const result = orderChannels(channels, new Map([
      [optionKey(1), 0.12],
      [optionKey(2), 0.71],
      [optionKey(3), 0.17],
    ]));
    expect(result).toEqual({ orderedIds: [2, 3, 1], suggestedIds: [2] });
  });

  test("still sorts, without suggesting, when confidence is weak", () => {
    const result = orderChannels(channels, new Map([
      [optionKey(1), 0.32],
      [optionKey(2), 0.33],
      [optionKey(3), 0.35],
    ]));
    expect(result).toEqual({ orderedIds: [3, 2, 1], suggestedIds: [] });
  });

  test("sorts a long list where the top pick is well under 20%", () => {
    const many: Channel[] = Array.from({ length: 120 }, (_, index) => ({ id: index + 1, slug: `c${index + 1}`, title: `C${index + 1}`, description: "", visibility: "private" }));
    const probabilities = new Map(many.map(({ id }) => [optionKey(id), id === 87 ? 0.09 : id === 40 ? 0.06 : 0.85 / 118]));
    const result = orderChannels(many, probabilities);
    expect(result?.orderedIds.slice(0, 2)).toEqual([87, 40]);
    expect(result?.suggestedIds).toEqual([]);
  });

  test("rejects incomplete probabilities", () => {
    const result = orderChannels(channels, new Map([
      [optionKey(1), 0.5],
      [optionKey(2), 0.5],
    ]));
    expect(result).toBeNull();
  });
});

describe("rankSubset", () => {
  test("orders search results by the full-list ranking", () => {
    const ranking = { orderedIds: [3, 1, 2, 4], suggestedIds: [3, 1] };
    const channels = [1, 2, 3].map((id) => ({ id, slug: `c${id}`, title: `C${id}`, description: "", visibility: "private" as const }));
    expect(rankSubset(ranking, channels)).toEqual({ orderedIds: [3, 1, 2], suggestedIds: [3, 1] });
    expect(rankSubset(ranking, channels.slice(1, 2))).toEqual({ orderedIds: [2], suggestedIds: [] });
  });
});
