"use client";
/* The printed reference and map coordinates are not GPS. Image and SVG share one transform. */
/* eslint-disable @next/next/no-img-element */
import { useEffect, useId, useRef, useState } from "react";
import type { Content } from "@/lib/types";
import type { NavigationGraph, WalkingRoute } from "@/lib/navigation";
import { Icon } from "./icon";

type Camera = { scale: number; x: number; y: number };
export function CampusMap({
  locations = [],
  graph,
  route,
  selectedId,
  onSelect,
}: {
  locations?: Content[];
  graph?: NavigationGraph | null;
  route?: WalkingRoute | null;
  selectedId?: string;
  onSelect?: (id: string) => void;
}) {
  const [camera, setCamera] = useState<Camera>({ scale: 1, x: 0, y: 0 }),
    [full, setFull] = useState(false),
    [size, setSize] = useState({ width: 1024, height: 480 });
  const viewport = useRef<HTMLDivElement>(null),
    section = useRef<HTMLElement>(null),
    fitted = useRef(false),
    open = useRef<HTMLButtonElement>(null),
    close = useRef<HTMLButtonElement>(null);
  const pointers = useRef(new Map<number, { x: number; y: number }>()),
    previousDistance = useRef<number | null>(null);
  const arrowId = useId().replace(/:/g, "");
  const factor = Math.min(size.width / 1024, size.height / 589),
    stageWidth = 1024 * factor,
    stageHeight = 589 * factor,
    screenFactor = factor * camera.scale;
  useEffect(() => {
    const node = viewport.current;
    if (!node) return;
    const observer = new ResizeObserver(([entry]) => {
      const { width, height } = entry.contentRect;
      setSize({ width, height });
      if (!fitted.current && route?.points.length) {
        const points = route.points,
          left = Math.min(...points.map((n) => n.x)),
          right = Math.max(...points.map((n) => n.x)),
          top = Math.min(...points.map((n) => n.y)),
          bottom = Math.max(...points.map((n) => n.y));
        const base = Math.min(width / 1024, height / 589);
        const scale = Math.min(
          2.6,
          Math.max(
            1,
            Math.min(
              (width - 80) / Math.max(50, (right - left) * 1024 * base),
              (height - 80) / Math.max(50, (bottom - top) * 589 * base),
            ),
          ),
        );
        setCamera({
          scale,
          x: -((left + right) / 2 - 0.5) * 1024 * base * scale,
          y: -((top + bottom) / 2 - 0.5) * 589 * base * scale,
        });
        fitted.current = true;
      }
    });
    observer.observe(node);
    const wheel = (event: WheelEvent) => {
      event.preventDefault();
      setCamera((old) => ({
        ...old,
        scale: Math.max(
          1,
          Math.min(6, old.scale + (event.deltaY < 0 ? 0.15 : -0.15)),
        ),
      }));
    };
    node.addEventListener("wheel", wheel, { passive: false });
    return () => {
      observer.disconnect();
      node.removeEventListener("wheel", wheel);
    };
  }, [route]);
  useEffect(() => {
    if (!full) return;
    close.current?.focus();
    const old = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    return () => {
      document.body.style.overflow = old;
    };
  }, [full]);
  const exit = () => {
    setFull(false);
    requestAnimationFrame(() => open.current?.focus());
  };
  const reset = () => setCamera({ scale: 1, x: 0, y: 0 });
  const zoom = (amount: number) =>
    setCamera((old) => ({
      ...old,
      scale: Math.max(1, Math.min(6, old.scale + amount)),
    }));
  const clusters = new Map<string, Content[]>();
  for (const item of locations) {
    const position = graph?.markers[item.id] ?? item.details.position;
    if (position) {
      const key = `${position.x}:${position.y}`;
      clusters.set(key, [...(clusters.get(key) ?? []), item]);
    }
  }
  return (
    <section
      ref={section}
      role={full ? "dialog" : "region"}
      aria-modal={full ? true : undefined}
      aria-label="Interactive DNSC campus map"
      className={`map ${full ? "fullscreen" : ""}`}
      data-testid="campus-map"
      onKeyDown={(event) => {
        if (full && event.key === "Escape") {
          event.preventDefault();
          exit();
        }
        if (full && event.key === "Tab") {
          const controls = section.current?.querySelectorAll<HTMLElement>(
            'button:not([disabled]),[tabindex="0"],a[href]',
          );
          if (controls?.length) {
            const first = controls[0],
              last = controls[controls.length - 1];
            if (event.shiftKey && document.activeElement === first) {
              event.preventDefault();
              last.focus();
            } else if (!event.shiftKey && document.activeElement === last) {
              event.preventDefault();
              first.focus();
            }
          }
        }
      }}
    >
      <div className="map-toolbar">
        <div>
          <Icon name="map" />
          <span>DNSC campus map</span>
          <small aria-live="polite">{Math.round(camera.scale * 100)}%</small>
        </div>
        <div className="map-controls">
          <button
            className="icon-button"
            onClick={() => zoom(0.5)}
            aria-label="Zoom in"
          >
            <Icon name="plus" size={18} />
          </button>
          <button
            className="icon-button"
            onClick={() => zoom(-0.5)}
            aria-label="Zoom out"
          >
            <Icon name="minus" size={18} />
          </button>
          <button
            className="icon-button"
            onClick={reset}
            aria-label="Reset map"
          >
            <Icon name="reset" size={18} />
          </button>
          <button
            ref={full ? close : open}
            className="icon-button"
            onClick={() => (full ? exit() : setFull(true))}
            aria-label={full ? "Close full-screen map" : "Full-screen map"}
          >
            <Icon name={full ? "close" : "expand"} size={18} />
          </button>
        </div>
      </div>
      <div
        ref={viewport}
        className="map-viewport"
        tabIndex={0}
        aria-label="Drag to pan. Use arrow keys to pan and zoom buttons to magnify."
        onKeyDown={(event) => {
          const delta: Record<string, [number, number]> = {
            ArrowLeft: [30, 0],
            ArrowRight: [-30, 0],
            ArrowUp: [0, 30],
            ArrowDown: [0, -30],
          };
          if (delta[event.key]) {
            event.preventDefault();
            const [x, y] = delta[event.key];
            setCamera((old) => ({ ...old, x: old.x + x, y: old.y + y }));
          }
        }}
        onPointerDown={(event) => {
          if ((event.target as Element).closest('[role="button"]')) return;
          event.currentTarget.setPointerCapture(event.pointerId);
          pointers.current.set(event.pointerId, {
            x: event.clientX,
            y: event.clientY,
          });
        }}
        onPointerMove={(event) => {
          const previous = pointers.current.get(event.pointerId);
          if (!previous) return;
          pointers.current.set(event.pointerId, {
            x: event.clientX,
            y: event.clientY,
          });
          if (pointers.current.size === 2) {
            const [a, b] = [...pointers.current.values()],
              distance = Math.hypot(a.x - b.x, a.y - b.y),
              last = previousDistance.current;
            if (last)
              setCamera((old) => ({
                ...old,
                scale: Math.max(1, Math.min(6, (old.scale * distance) / last)),
              }));
            previousDistance.current = distance;
          } else
            setCamera((old) => ({
              ...old,
              x: old.x + event.clientX - previous.x,
              y: old.y + event.clientY - previous.y,
            }));
        }}
        onPointerUp={(event) => {
          pointers.current.delete(event.pointerId);
          previousDistance.current = null;
        }}
        onPointerCancel={(event) => {
          pointers.current.delete(event.pointerId);
          previousDistance.current = null;
        }}
      >
        <div
          className="map-stage"
          data-testid="map-stage"
          style={{
            width: stageWidth,
            height: stageHeight,
            marginLeft: -stageWidth / 2,
            marginTop: -stageHeight / 2,
            transform: `translate(${camera.x}px,${camera.y}px) scale(${camera.scale})`,
          }}
        >
          <img
            src="/images/DNSC_MAP.jpg"
            alt="Original DNSC campus map showing campus buildings and offices"
            draggable={false}
            width={1024}
            height={589}
          />
          <svg
            className="map-overlay"
            viewBox="0 0 1024 589"
            aria-label="Campus location markers and selected walking route"
          >
            <defs>
              <marker
                id={arrowId}
                markerWidth={10 / screenFactor}
                markerHeight={10 / screenFactor}
                markerUnits="userSpaceOnUse"
                viewBox="0 0 6 6"
                refX="5"
                refY="3"
                orient="auto"
              >
                <path d="M0 0 6 3 0 6Z" fill="#14543b" />
              </marker>
            </defs>
            {route?.status === "available" && (
              <polyline
                data-testid="walking-route"
                points={route.points
                  .map((n) => `${n.x * 1024},${n.y * 589}`)
                  .join(" ")}
                fill="none"
                stroke="#14543b"
                strokeWidth={3.5 / screenFactor}
                strokeLinejoin="round"
                strokeLinecap="round"
                markerEnd={`url(#${arrowId})`}
              />
            )}
            {[...clusters.values()].map((cluster) => {
              const item =
                  cluster.find((x) => x.id === selectedId) ??
                  cluster.find((x) => x.details.sourceIds?.includes("map")) ??
                  cluster[0],
                p = graph?.markers[item.id] ?? item.details.position!,
                selected = item.id === selectedId;
              return (
                <g
                  key={item.id}
                  role="button"
                  tabIndex={0}
                  aria-label={`Map location: ${cluster.map((x) => x.title).join(", ")}`}
                  onClick={() => onSelect?.(item.id)}
                  onKeyDown={(event) => {
                    if (event.key === "Enter" || event.key === " ") {
                      event.preventDefault();
                      onSelect?.(item.id);
                    }
                  }}
                >
                  <title>{cluster.map((x) => x.title).join(", ")}</title>
                  <circle
                    cx={p.x * 1024}
                    cy={p.y * 589}
                    r={Math.max(10, 22 / screenFactor)}
                    fill="transparent"
                  />
                  <circle
                    data-location-id={item.id}
                    cx={p.x * 1024}
                    cy={p.y * 589}
                    r={(selected ? 7 : 4) / screenFactor}
                    fill={selected ? "#14543b" : "#fff"}
                    stroke="#14543b"
                    strokeWidth={selected ? 2 : 1.5}
                    vectorEffect="non-scaling-stroke"
                  />
                  {selected && (
                    <text
                      x={Math.min(820, Math.max(8, p.x * 1024 - 40))}
                      y={p.y * 589 + 20 / screenFactor}
                      fontSize={11 / screenFactor}
                      fill="#0b3828"
                      stroke="#fff"
                      strokeWidth={3 / screenFactor}
                      paintOrder="stroke"
                      fontWeight="600"
                    >
                      {item.title}
                    </text>
                  )}
                </g>
              );
            })}
            {route?.status === "available" &&
              route.steps.map((step) => {
                const p = route.points[step.startIndex];
                return (
                  <g
                    key={step.number}
                    data-route-step={step.number}
                    pointerEvents="none"
                  >
                    <circle
                      cx={p.x * 1024}
                      cy={p.y * 589}
                      r={9 / screenFactor}
                      fill={step.action === "start" ? "#246d91" : "#14543b"}
                      stroke="white"
                      strokeWidth="1.5"
                      vectorEffect="non-scaling-stroke"
                    />
                    <text
                      x={p.x * 1024}
                      y={p.y * 589}
                      textAnchor="middle"
                      dominantBaseline="central"
                      fill="white"
                      fontSize={10 / screenFactor}
                      fontWeight="600"
                    >
                      {step.number}
                    </text>
                  </g>
                );
              })}
          </svg>
        </div>
      </div>
      <div className="map-caption">
        <Icon name="pin" size={16} />
        <p>
          Original supplied map. Printed reference point, not live GPS. Drag,
          pinch or use the controls.
        </p>
      </div>
    </section>
  );
}
