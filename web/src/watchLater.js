import { useEffect, useState } from "react";

const KEY = "moc_watch_later";

export function watchLaterIds() {
  try {
    const value = JSON.parse(localStorage.getItem(KEY) || "[]");
    return Array.isArray(value) ? value.filter((id) => typeof id === "string") : [];
  } catch {
    return [];
  }
}

export function toggleWatchLater(id) {
  const current = watchLaterIds();
  const next = current.includes(id) ? current.filter((item) => item !== id) : [id, ...current];
  localStorage.setItem(KEY, JSON.stringify(next));
  window.dispatchEvent(new Event("moc-watch-later"));
  return next;
}

export function useWatchLater() {
  const [ids, setIds] = useState(watchLaterIds);

  useEffect(() => {
    const sync = () => setIds(watchLaterIds());
    window.addEventListener("moc-watch-later", sync);
    window.addEventListener("storage", sync);
    return () => {
      window.removeEventListener("moc-watch-later", sync);
      window.removeEventListener("storage", sync);
    };
  }, []);

  return ids;
}
