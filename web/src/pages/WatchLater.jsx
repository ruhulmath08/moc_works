import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import Pager from "../components/Pager.jsx";
import Shell from "../components/Shell.jsx";
import VideoCard from "../components/VideoCard.jsx";
import { apiFetch, readJson, startSessionWatch, stopSessionWatch } from "../session.js";
import { useWatchLater } from "../watchLater.js";

const PAGE_SIZE = 12;

export default function WatchLater() {
  const saved = useWatchLater();
  const [page, setPage] = useState(1);
  const [videos, setVideos] = useState([]);
  const [status, setStatus] = useState("");
  const [loading, setLoading] = useState(true);
  const pages = Math.ceil(saved.length / PAGE_SIZE);
  const currentPage = Math.min(page, Math.max(pages, 1));

  useEffect(() => {
    startSessionWatch();
    return () => stopSessionWatch();
  }, []);

  useEffect(() => {
    if (page > pages && pages > 0) {
      setPage(pages);
    }
  }, [page, pages]);

  useEffect(() => {
    let cancelled = false;
    const pageIds = saved.slice((currentPage - 1) * PAGE_SIZE, currentPage * PAGE_SIZE);
    if (!pageIds.length) {
      setVideos([]);
      setLoading(false);
      setStatus("");
      return undefined;
    }
    const request = new URLSearchParams();
    request.set("ids", pageIds.join(","));
    request.set("page_size", String(pageIds.length));
    setLoading(true);
    setStatus("");
    apiFetch(`/api/v1/videos?${request}`)
      .then(async (response) => {
        if (!response || cancelled) {
          return;
        }
        const payload = await readJson(response);
        if (!cancelled && response.ok && payload) {
          setVideos(payload.videos || []);
        } else if (!cancelled) {
          setVideos([]);
          setStatus("Saved videos could not be loaded.");
        }
      })
      .catch(() => {
        if (!cancelled) {
          setVideos([]);
          setStatus("Cannot reach the API. Start it on port 8000 and try again.");
        }
      })
      .finally(() => {
        if (!cancelled) {
          setLoading(false);
        }
      });
    return () => {
      cancelled = true;
    };
  }, [saved, currentPage]);

  function goToPage(next) {
    setPage(next);
    window.scrollTo(0, 0);
  }

  const start = saved.length ? (currentPage - 1) * PAGE_SIZE + 1 : 0;
  const end = Math.min(currentPage * PAGE_SIZE, saved.length);

  return (
    <Shell title="Watch Later · Moc Works">
      <main className="page">
        <h1 className="page-title">Watch Later</h1>
        {status ? (
          <p className="banner" role="status">
            {status}
          </p>
        ) : null}
        {loading ? (
          <div className="grid" aria-busy="true">
            {Array.from({ length: 4 }, (_, index) => (
              <div className="skeleton" key={index} />
            ))}
          </div>
        ) : videos.length ? (
          <div className="grid">
            {videos.map((video) => (
              <VideoCard key={video.id} video={video} />
            ))}
          </div>
        ) : (
          <p className="empty">
            Nothing saved yet. On Home, choose Watch later on a video. <Link to="/videos">Back to Home</Link>
          </p>
        )}
        {!loading && saved.length ? (
          <p className="pager-meta">
            {start}–{end} of {saved.length}
          </p>
        ) : null}
        {!loading ? <Pager page={currentPage} pages={pages} onPage={goToPage} /> : null}
      </main>
    </Shell>
  );
}
