"use client";
import { useMemo, useState, useTransition } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";
import type { Content } from "@/lib/types";
import { search } from "@/lib/search";
import {
  walkingRoute,
  type NavigationGraph,
  type WalkingRoute,
} from "@/lib/navigation";
import { CampusMap } from "./campus-map";
import { Icon } from "./icon";
import { SaveButton } from "./save-button";
import { SourceInfo } from "./source-info";
export function CampusExplorer({
  items,
  graph,
  initialDestination = "",
  initialStart = "",
}: {
  items: Content[];
  graph: NavigationGraph | null;
  initialDestination?: string;
  initialStart?: string;
}) {
  const router = useRouter(),
    [refreshing, startRefresh] = useTransition();
  const [query, setQuery] = useState(""),
    [category, setCategory] = useState("All"),
    [selected, setSelected] = useState(initialDestination),
    [from, setFrom] = useState(initialStart),
    [to, setTo] = useState(
      initialDestination === initialStart ? "" : initialDestination,
    ),
    [route, setRoute] = useState<WalkingRoute | null>(null),
    [mapRevision, setMapRevision] = useState(0);
  const canRoute = !!from && !!to && from !== to;
  const item = items.find((x) => x.id === selected),
    destination = items.find((x) => x.id === to),
    destinationLabel =
      to === "REF" ? "Printed YOU ARE HERE reference" : destination?.title;
  const categories = ["All", ...new Set(items.map((x) => x.category))];
  const visible = useMemo(
    () =>
      (query.trim() ? search(items, query) : items).filter(
        (x) => category === "All" || x.category === category,
      ),
    [items, query, category],
  );
  const select = (id: string) => {
    if (id === from) return;
    setSelected(id);
    setTo(id);
    setRoute(null);
  };
  const clearRoute = () => {
    setFrom("");
    setTo("");
    setSelected("");
    setRoute(null);
    setMapRevision((value) => value + 1);
    // Do not let a later map-data refresh restore a cleared contextual link.
    const url = new URL(window.location.href);
    url.searchParams.delete("from");
    url.searchParams.delete("to");
    window.history.replaceState(null, "", url);
  };
  return (
    <>
      <div className="actions" style={{ marginBottom: 18 }}>
        <button
          className="secondary"
          disabled={refreshing}
          onClick={() => {
            setRoute(null);
            startRefresh(() => router.refresh());
          }}
        >
          <Icon name="reset" size={17} />
          {refreshing ? "Refreshing map data…" : "Refresh map data"}
        </button>
        <span className="fine-print">
          Reload published pathway corrections. Current physical access still
          needs confirmation.
        </span>
      </div>
      <div className="campus-layout">
        <div className="campus-map-column">
          <CampusMap
            key={`${mapRevision}:${route ? `${route.from}:${route.to}:${route.status}` : "explore"}`}
            locations={items}
            graph={graph}
            route={route}
            selectedId={selected}
            onSelect={select}
          />
          <div className="route-disclaimer">
            <Icon name="route" />
            <p>
              <strong>
                Map-based guidance — physical verification pending.
              </strong>{" "}
              Routes follow identifiable paths on this map. Check campus signs
              and current access; no distance, travel time, entrance or
              accessibility is certified.
            </p>
          </div>
        </div>
        <section className="directions-panel" aria-label="Walking directions">
          <div className="panel-heading">
            <Icon name="route" />
            <h2>A way to get there.</h2>
          </div>
          <p className="muted">
            Choose a known starting reference and your destination.
          </p>
          <form
            onSubmit={(event) => {
              event.preventDefault();
              if (!canRoute) return;
              setSelected(to);
              setRoute(walkingRoute(graph, from, to, destination?.title));
            }}
          >
            <label htmlFor="route-start">Starting location</label>
            <select
              id="route-start"
              value={from}
              onChange={(event) => {
                if (event.target.value === to) return;
                setFrom(event.target.value);
                setRoute(null);
              }}
            >
              <option value="">Select starting location</option>
              <option value="REF" disabled={to === "REF"}>
                Printed YOU ARE HERE reference
              </option>
              {items.map((x) => (
                <option key={x.id} value={x.id} disabled={x.id === to}>
                  {x.title}
                  {graph?.destinations[x.id] ? "" : " — map position only"}
                </option>
              ))}
            </select>
            <div className="swap-row">
              <span className="fine-print">
                Fixed map reference, not your live position
              </span>
              <button
                type="button"
                className="icon-button"
                aria-label="Swap starting location and destination"
                disabled={!canRoute}
                onClick={() => {
                  setFrom(to);
                  setTo(from);
                  setSelected(from);
                  setRoute(null);
                }}
              >
                <Icon name="swap" size={17} />
              </button>
            </div>
            <label htmlFor="route-destination">Destination</label>
            <select
              id="route-destination"
              value={to}
              onChange={(event) => {
                select(event.target.value);
              }}
            >
              <option value="">Select destination</option>
              <option value="REF" disabled={from === "REF"}>
                Printed YOU ARE HERE reference
              </option>
              {items.map((x) => (
                <option value={x.id} key={x.id} disabled={x.id === from}>
                  {x.title}
                </option>
              ))}
            </select>
            <button className="route-submit" disabled={!canRoute}>
              <Icon name="route" size={18} />
              Get Directions
            </button>
            <button type="button" className="text-button" onClick={clearRoute}>
              Clear Route
            </button>
          </form>
          {route && (
            <div className="route-results" aria-live="polite">
              <div className="section-heading-inline">
                <h3>
                  {route.status === "available"
                    ? "Your walking guide"
                    : "Map reference"}
                </h3>
              </div>
              <p className="fine-print">
                From{" "}
                {from === "REF"
                  ? "the printed YOU ARE HERE point"
                  : items.find((x) => x.id === from)?.title}{" "}
                to {destinationLabel}
              </p>
              {route.status === "available" ? (
                <ol className="route-steps">
                  {route.steps.map((step) => (
                    <li key={step.number}>
                      <span>{step.number}</span>
                      <div>
                        <strong>
                          {step.action === "left"
                            ? "Turn left"
                            : step.action === "right"
                              ? "Turn right"
                              : step.action === "arrive"
                                ? "Mapped destination"
                                : step.action === "around"
                                  ? "Turn around"
                                  : step.action === "start"
                                    ? "Set your direction"
                                    : "Continue"}
                        </strong>
                        <p>{step.text}</p>
                      </div>
                    </li>
                  ))}
                </ol>
              ) : (
                <p className="notice">{route.message}</p>
              )}
            </div>
          )}
          {item && (
            <div className="selected-place">
              <p className="eyebrow">{item.category}</p>
              <h3>{item.title}</h3>
              <p>{item.body}</p>
              {!!item.details.nearbyLandmarks?.length && (
                <p className="fine-print">
                  <strong>Nearby on the map:</strong>{" "}
                  {item.details.nearbyLandmarks.join(" · ")}
                </p>
              )}
              <Link className="text-link" href={`/content/${item.id}`}>
                Location details <Icon name="arrow" size={16} />
              </Link>
              <SaveButton
                contentId={item.id}
                available={!item.pendingSharedPublication}
                compact
              />
              <SourceInfo item={item} />
            </div>
          )}
        </section>
      </div>
      <section className="location-directory">
        <div className="section-heading-row">
          <div>
            <p className="eyebrow">Make a place familiar</p>
            <h2>Find your place.</h2>
          </div>
          <p>
            Search offices, buildings and facilities. A map position is
            available even when a reliable pathway connection is not.
          </p>
        </div>
        <label htmlFor="campus-search">Search locations</label>
        <div className="search-box">
          <Icon name="search" />
          <input
            id="campus-search"
            type="search"
            value={query}
            placeholder="Try Library, Clinic or Administration"
            onChange={(event) => setQuery(event.target.value)}
          />
        </div>
        <div className="filters" aria-label="Category filters">
          {categories.map((c) => (
            <button
              key={c}
              aria-pressed={category === c}
              onClick={() => setCategory(c)}
            >
              {c}
            </button>
          ))}
        </div>
        <p className="result-count" aria-live="polite">
          {visible.length} {visible.length === 1 ? "result" : "results"}
        </p>
        <div className="location-grid">
          {visible.map((location) => (
            <article className="location-row" key={location.id}>
              <Icon name="pin" />
              <div>
                <p className="eyebrow">{location.category}</p>
                <h3>
                  <Link href={`/content/${location.id}`}>{location.title}</Link>
                </h3>
                <p>
                  {location.details.building ||
                    location.details.nearbyLandmarks?.join(" · ") ||
                    "Supplied map reference"}
                </p>
                <div className="inline-actions">
                  <button
                    className="text-button"
                    onClick={() => {
                      select(location.id);
                      document
                        .querySelector('[data-testid="campus-map"]')
                        ?.scrollIntoView({
                          block: "center",
                          behavior: window.matchMedia(
                            "(prefers-reduced-motion: reduce)",
                          ).matches
                            ? "instant"
                            : "smooth",
                        });
                    }}
                  >
                    View on Map <Icon name="arrow" size={13} />
                  </button>
                  <Link href={`/content/${location.id}`}>Details</Link>
                </div>
              </div>
            </article>
          ))}
        </div>
        {!visible.length && (
          <div className="empty-state">
            <Icon name="search" size={32} />
            <h3>No locations found</h3>
            <p>Try a complete place name or choose another category.</p>
            <button
              className="secondary"
              onClick={() => {
                setQuery("");
                setCategory("All");
              }}
            >
              Clear search
            </button>
          </div>
        )}
      </section>
    </>
  );
}
