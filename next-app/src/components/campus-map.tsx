"use client";
/* The supplied campus image is an interactive map, not a geolocation service. */
/* eslint-disable @next/next/no-img-element */
import { useEffect, useRef, useState } from "react";
export function CampusMap() {
  const [scale, setScale] = useState(1),
    [offset, setOffset] = useState({ x: 0, y: 0 }),
    [full, setFull] = useState(false);
  const pointers = useRef(new Map<number, { x: number; y: number }>());
  const previousDistance = useRef<number | null>(null);
  const close = useRef<HTMLButtonElement>(null),
    open = useRef<HTMLButtonElement>(null);
  useEffect(() => {
    if (!full) return;
    close.current?.focus();
    const escape = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        setFull(false);
        open.current?.focus();
      }
    };
    const old = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    window.addEventListener("keydown", escape);
    return () => {
      document.body.style.overflow = old;
      window.removeEventListener("keydown", escape);
    };
  }, [full]);
  function zoom(value: number) {
    setScale(Math.max(1, Math.min(6, value)));
  }
  return (
    <section
      className={`map ${full ? "fullscreen" : ""}`}
      aria-label="Interactive DNSC campus map"
    >
      <div className="actions">
        <button onClick={() => zoom(scale + 0.5)} aria-label="Zoom in">
          Zoom in
        </button>
        <button onClick={() => zoom(scale - 0.5)} aria-label="Zoom out">
          Zoom out
        </button>
        <button
          className="secondary"
          onClick={() => {
            setScale(1);
            setOffset({ x: 0, y: 0 });
          }}
        >
          Reset map
        </button>
        <button
          ref={full ? close : open}
          className="secondary"
          onClick={() => {
            setFull(!full);
            if (full) open.current?.focus();
          }}
        >
          {full ? "Close full-screen map" : "Full-screen map"}
        </button>
        <span>{Math.round(scale * 100)}%</span>
      </div>
      <div
        className="map-viewport"
        tabIndex={0}
        aria-label="Drag to pan. Use arrow keys to pan and zoom buttons to magnify."
        onKeyDown={(e) => {
          const delta: Record<string, [number, number]> = {
            ArrowLeft: [30, 0],
            ArrowRight: [-30, 0],
            ArrowUp: [0, 30],
            ArrowDown: [0, -30],
          };
          if (delta[e.key]) {
            e.preventDefault();
            const [x, y] = delta[e.key];
            setOffset((o) => ({ x: o.x + x, y: o.y + y }));
          }
        }}
        onWheel={(e) => zoom(scale + (e.deltaY < 0 ? 0.15 : -0.15))}
        onPointerDown={(e) => {
          e.currentTarget.setPointerCapture(e.pointerId);
          pointers.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
        }}
        onPointerMove={(e) => {
          const previous = pointers.current.get(e.pointerId);
          if (!previous) return;
          pointers.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
          if (pointers.current.size === 2) {
            const [a, b] = [...pointers.current.values()];
            const d = Math.hypot(a.x - b.x, a.y - b.y);
            if (previousDistance.current)
              zoom((scale * d) / previousDistance.current);
            previousDistance.current = d;
          } else {
            setOffset((o) => ({
              x: o.x + e.clientX - previous.x,
              y: o.y + e.clientY - previous.y,
            }));
          }
        }}
        onPointerUp={(e) => {
          pointers.current.delete(e.pointerId);
          previousDistance.current = null;
        }}
        onPointerCancel={(e) => {
          pointers.current.delete(e.pointerId);
          previousDistance.current = null;
        }}
      >
        <img
          src="/images/DNSC_MAP.jpg"
          alt="Original DNSC campus map showing campus buildings and offices"
          draggable={false}
          style={{
            transform: `translate(${offset.x}px,${offset.y}px) scale(${scale})`,
          }}
        />
      </div>
      <p className="muted" style={{ padding: "0 14px" }}>
        Drag to explore. Pinch, scroll, or use the zoom controls. Press Escape
        to exit full-screen viewing.
      </p>
    </section>
  );
}
