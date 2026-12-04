"use client";
import { useRef, useState } from "react";
import Link from "next/link";
import {
  answerQuestion,
  suggestedQuestions,
  type CampusAnswer,
} from "@/lib/assistant";
import type { Content } from "@/lib/types";
import type { NavigationGraph } from "@/lib/navigation";
import { SourceInfo } from "./source-info";
import { CatalogExplorer } from "./catalog-explorer";
import { Icon } from "./icon";

export function AskCampus({
  items,
  graph,
}: {
  items: Content[];
  graph: NavigationGraph | null;
}) {
  const [question, setQuestion] = useState("");
  const [history, setHistory] = useState<
    { question: string; answer: CampusAnswer }[]
  >([]);
  const answerRef = useRef<HTMLDivElement>(null);
  function ask(value: string) {
    if (!value.trim()) return;
    setHistory((old) => [
      ...old.slice(-9),
      {
        question: value.trim(),
        answer: answerQuestion(items, value, graph, old.at(-1)?.answer),
      },
    ]);
    setQuestion("");
    requestAnimationFrame(() =>
      answerRef.current?.scrollIntoView({
        block: "start",
        behavior: matchMedia("(prefers-reduced-motion: reduce)").matches
          ? "instant"
          : "smooth",
      }),
    );
  }
  return (
    <div className="assistant-layout">
      <section className="assistant-main">
        {!history.length && (
          <div className="assistant-welcome">
            <span className="assistant-symbol">
              <Icon name="chat" size={28} />
            </span>
            <h2>What’s on your mind?</h2>
            <p>
              Find a place, prepare for a procedure or ask about campus life.
            </p>
            <div className="suggestion-grid">
              {suggestedQuestions.map((q) => (
                <button key={q} className="secondary" onClick={() => ask(q)}>
                  {q}
                  <Icon name="arrow" size={16} />
                </button>
              ))}
            </div>
          </div>
        )}
        {history.map(({ question: q, answer: a }, index) => (
          <div
            className="conversation-turn"
            key={index}
            ref={index === history.length - 1 ? answerRef : undefined}
          >
            <div className="student-question">
              <span>You asked</span>
              <p>{q}</p>
            </div>
            <article
              className="campus-answer"
              aria-live={index === history.length - 1 ? "polite" : "off"}
            >
              <div className="answer-heading">
                <Icon name="chat" size={20} />
                <span>CampusGuide</span>
                <span className="answer-label">Guide-based answer</span>
              </div>
              <h2>{a.title}</h2>
              <p className="preline">{a.text}</p>
              {a.candidates?.length ? (
                <div className="clarification-options">
                  {a.candidates.map((item) => (
                    <button
                      className="secondary"
                      key={item.id}
                      onClick={() => ask(item.title)}
                    >
                      {item.title}
                      <Icon name="arrow" size={15} />
                    </button>
                  ))}
                </div>
              ) : null}
              {a.requirements && (
                <>
                  <h3>What to prepare</h3>
                  <ul>
                    {a.requirements.map((r) => (
                      <li key={r}>{r}</li>
                    ))}
                  </ul>
                </>
              )}
              {a.steps && (
                <>
                  <h3>Step by step</h3>
                  <ol>
                    {a.steps.map((r) => (
                      <li key={r}>{r}</li>
                    ))}
                  </ol>
                </>
              )}
              {a.route?.status === "available" && (
                <>
                  <p className="notice">
                    Map-based guidance — physical verification pending.
                  </p>
                  <ol>
                    {a.route.steps.map((step) => (
                      <li key={step.number}>{step.text}</li>
                    ))}
                  </ol>
                </>
              )}
              <div className="inline-actions">
                {a.record && (
                  <Link href={`/content/${a.record.id}`}>
                    View full guide <Icon name="arrow" size={14} />
                  </Link>
                )}
                {a.location && (
                  <Link
                    href={`/campus?to=${a.location.id}${a.start ? `&from=${a.start.id}` : ""}`}
                  >
                    {a.route?.status === "available"
                      ? "View Route on Map"
                      : "View location on map"}{" "}
                    <Icon name="map" size={15} />
                  </Link>
                )}
                {a.related?.map((item) => (
                  <Link key={item.id} href={`/content/${item.id}`}>
                    {item.title}
                  </Link>
                ))}
              </div>
              {a.record && <SourceInfo item={a.record} />}
            </article>
          </div>
        ))}
        <form
          className="question-composer"
          onSubmit={(e) => {
            e.preventDefault();
            ask(question);
          }}
        >
          <label htmlFor="campus-question">Ask a campus question</label>
          <div className="composer-row">
            <input
              id="campus-question"
              value={question}
              onChange={(e) => setQuestion(e.target.value)}
              maxLength={500}
              placeholder="Where is the library?"
              required
            />
            <button aria-label="Send question" disabled={!question.trim()}>
              <Icon name="arrow" size={20} />
            </button>
          </div>
          <div className="composer-footer">
            <p className="fine-print">
              Uses the campus guide, not a general AI model. Confirm changing
              requirements with the office.
            </p>
            {!!history.length && (
              <button
                type="button"
                className="text-button"
                onClick={() => {
                  setHistory([]);
                  setQuestion("");
                }}
              >
                Clear conversation
              </button>
            )}
          </div>
        </form>
        <details className="faq-library">
          <summary>
            View all FAQs · {items.filter((x) => x.kind === "faq").length}{" "}
            questions
          </summary>
          <CatalogExplorer
            items={items.filter((x) => x.kind === "faq")}
            mode="faq"
          />
        </details>
      </section>
      <aside className="assistant-aside">
        <p className="eyebrow">Good questions start here</p>
        <h3>A little clarity, one question at a time.</h3>
        <p>
          Try a full office name or a specific procedure. If several places
          match, I’ll ask you to choose.
        </p>
        <div className="topic-links">
          {[
            ["Find a building", "/campus"],
            ["Prepare documents", "/procedures"],
            ["Know the college", "/information"],
            ["Download the app", "/download"],
          ].map(([text, href]) => (
            <Link href={href} key={href}>
              {text}
              <Icon name="arrow" size={15} />
            </Link>
          ))}
        </div>
        <p className="fine-print">
          English plus selected Filipino and Cebuano phrases. Translation and
          live campus updates are not provided.
        </p>
      </aside>
    </div>
  );
}
