import { test } from "node:test";
import assert from "node:assert/strict";
import raw from "../src/data/catalog.json";
import { search, tokens } from "../src/lib/search";
import type { Content } from "../src/lib/types";
const items = raw as Content[];
test("each original predefined FAQ and keyword returns its own stored answer", () => {
  const faqs = items.filter((item) => item.kind === "faq");
  const keywords: Record<string, string> = {
    FAQ001: "registrar",
    FAQ002: "library",
    FAQ003: "accounting",
    FAQ004: "student ID",
    FAQ005: "enroll",
  };
  assert.equal(faqs.length, 5);
  for (const faq of faqs) {
    for (const query of [faq.title, keywords[faq.id]]) {
      const result = search(faqs, query)[0];
      assert.equal(result?.id, faq.id, query);
      assert.equal(result.body, faq.body, query);
      assert.ok(result.body.trim());
    }
  }
});
test("ID remains a searchable campus keyword", () => {
  assert.deepEqual([...tokens("Where is my ID?")], ["id"]);
  assert.ok(search(items, "ID").some((x) => x.id === "FAQ004"));
});
test("FAQ matches whole words and rejects unrelated fragments", () => {
  const faqs = items.filter((x) => x.kind === "faq");
  for (const word of ["reg", "lib", "accounti", "grid", "astronomy", "the is"])
    assert.equal(search(faqs, word).length, 0, word);
  assert.equal(search(faqs, "Where is the registrar?")[0].id, "FAQ001");
});
test("search requires meaningful overlap", () => {
  assert.equal(search(items, "library astronomy galaxies").length, 0);
  assert.equal(search(items, "").length, 0);
  assert.equal(search(items, "student ID")[0].id, "PROC002");
});
test("preserved catalog IDs are unique and procedures resolve to locations", () => {
  assert.equal(items.length, 25);
  assert.equal(new Set(items.map((x) => x.id)).size, 25);
  for (const p of items.filter((x) => x.kind === "procedure"))
    assert.ok(
      items.some((x) => x.id === p.location_id && x.kind === "location"),
    );
});
