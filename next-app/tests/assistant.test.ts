import { test } from "node:test";
import assert from "node:assert/strict";
import raw from "../src/data/catalog.json";
import { mergeCatalog } from "../src/lib/knowledge";
import { answerQuestion } from "../src/lib/assistant";
import { navigationGraph } from "../src/lib/navigation";
import type { Content } from "../src/lib/types";
const items = mergeCatalog(raw as Content[]);
const ask = (q: string) => answerQuestion(items, q, navigationGraph);
test("supported English, Filipino and Cebuano forms resolve the same library", () => {
  for (const q of [
    "Where is the library?",
    "Can you show me where the library is?",
    "How do I get to the LIRC?",
    "Asa dapit ang library?",
    "Unsaon pag-adto sa library?",
    "Paano pumunta sa library?",
    "Where is the libary?",
  ]) {
    const answer = ask(q);
    assert.equal(answer.status, "answered", q);
    assert.equal(answer.record?.id, "LOC002", q);
  }
  assert.equal(ask("Paano pumunta sa library?").route?.status, "available");
  assert.equal(
    ask("How do I get from the library to the clinic?").start?.id,
    "LOC002",
  );
  assert.equal(
    ask("How do I get from the library to the clinic?").location?.id,
    "LOC006",
  );
});
test("procedure intents return stored requirements, steps and responsible office", () => {
  for (const q of [
    "What are the requirements for an ID?",
    "How do I get a student ID?",
    "Where do I apply for my student ID?",
  ])
    assert.equal(ask(q).record?.id, "PROC002", q);
  assert.equal(
    ask("What are the requirements for an ID?").requirements?.length,
    3,
  );
  assert.equal(ask("How do I enroll?").steps?.length, 5);
  assert.equal(
    ask("Where do I apply for my student ID?").location?.id,
    "LOC004",
  );
});
test("ambiguous and unsupported questions do not produce invented answers", () => {
  for (const q of [
    "reg",
    "lib",
    "accounti",
    "grid",
    "library astronomy galaxies",
    "What is the weather at the library?",
    "How do I repair a car with student ID?",
  ])
    assert.equal(ask(q).status, "unavailable", q);
  assert.equal(ask("Where is the gym or clinic?").status, "clarify");
  assert.equal(ask("Where is IAAS?").status, "clarify");
  assert.equal(ask("How do I find my institute building?").status, "clarify");
  assert.equal(
    ask("How do I get from library to an unknown hospital?").status,
    "clarify",
  );
  assert.equal(
    ask("What should I do about a lost student ID?").record?.kind,
    "faq",
  );
});
test("follow-ups require actual prior context and remain scoped to it", () => {
  const prior = ask("How do I get a student ID?");
  assert.equal(
    answerQuestion(items, "What are the requirements?", navigationGraph, prior)
      .record?.id,
    "PROC002",
  );
  assert.equal(
    answerQuestion(
      items,
      "How do I get there?",
      navigationGraph,
      ask("Where is the library?"),
    ).route?.status,
    "available",
  );
  assert.equal(ask("How do I get there?").status, "unavailable");
});
