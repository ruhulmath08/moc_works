import { useEffect, useState } from "react";
import { useSearchParams } from "react-router-dom";
import Pager from "../components/Pager.jsx";
import Shell from "../components/Shell.jsx";
import VideoCard from "../components/VideoCard.jsx";
import { useAccount } from "../components/useAccount.js";
import { apiFetch, readJson, startSessionWatch, stopSessionWatch } from "../session.js";

const PAGE_SIZE = 12;

export default function Videos() {
  const { error } = useAccount();
  const [category, setCategory] = useState("");
  const [sort, setSort] = useState("newest");
  const [categories, setCategories] = useState([]);
  const [videos, setVideos] = useState([]);
  const [total, setTotal] = useState(0);
  const [pages, setPages] = useState(0);
  const [status, setStatus] = useState("");
  const [loading, setLoading] = useState(true);
  const [params, setSearchParams] = useSearchParams();
  const query = (params.get("q") || "").trim();
  const page = Math.max(1, Number.parseInt(params.get("page") || "1", 10) || 1);

  useEffect(() => {
    startSessionWatch();
    return () => stopSessionWatch();
  }, []);

  useEffect(() => {
    let cancelled = false;
    const request = new URLSearchParams();
    if (category) {
      request.set("category", category);
    }
    if (sort) {
      request.set("sort", sort);
    }
    if (query) {
      request.set("q", query);
    }
    request.set("page", String(page));
    request.set("page_size", String(PAGE_SIZE));
    setStatus("");
    setLoading(true);
    apiFetch(`/api/v1/videos?${request}`)
      .then(async (response) => {
        if (!response || cancelled) {
          return;
        }
        const payload = await readJson(response);
        if (cancelled) {
          return;
        }
        if (!response.ok || !payload) {
          setVideos([]);
          setTotal(0);
          setPages(0);
          setStatus("The video list could not be loaded.");
          return;
        }
        const names = payload.categories || [];
        const nextPages = payload.pages || 0;
        setCategories(names);
        setCategory((current) => (names.includes(current) ? current : ""));
        setVideos(payload.videos || []);
        setTotal(payload.total || 0);
        setPages(nextPages);
        if (nextPages && page > nextPages) {
          goToPage(nextPages);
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
  }, [category, sort, query, page]);

  function goToPage(next) {
    const updated = new URLSearchParams(params);
    if (next <= 1) {
      updated.delete("page");
    } else {
      updated.set("page", String(next));
    }
    setSearchParams(updated);
    window.scrollTo(0, 0);
  }

  function chooseCategory(name) {
    setCategory(name);
    goToPage(1);
  }

  function chooseSort(value) {
    setSort(value);
    goToPage(1);
  }

  const start = total ? (page - 1) * PAGE_SIZE + 1 : 0;
  const end = Math.min(page * PAGE_SIZE, total);

  return (
    <Shell title="Home · Moc Works">
      <main className="page">
        <h1 className="sr-only">Home</h1>
        <div className="chips-row">
          <button className={category === "" ? "filter on" : "filter"} type="button" onClick={() => chooseCategory("")}>
            All
          </button>
          {categories.map((name) => (
            <button
              key={name}
              className={category === name ? "filter on" : "filter"}
              type="button"
              onClick={() => chooseCategory(name)}
            >
              {name}
            </button>
          ))}
          <label className="sort-label">
            <span className="sr-only">Sort</span>
            <select value={sort} onChange={(event) => chooseSort(event.target.value)}>
              <option value="newest">Newest</option>
              <option value="title">Title</option>
              <option value="views">Most played</option>
            </select>
          </label>
        </div>
        {status || error ? (
          <p className="banner" role="status">
            {status || error}
          </p>
        ) : null}
        {!loading && !videos.length && !status ? (
          <p className="empty">{query ? `No videos match “${query}”.` : "No videos in this category."}</p>
        ) : null}
        <div className="grid" aria-busy={loading}>
          {loading
            ? Array.from({ length: 8 }, (_, index) => <div className="skeleton" key={index} />)
            : videos.map((video) => <VideoCard key={video.id} video={video} />)}
        </div>
        {!loading && total ? (
          <p className="pager-meta">
            {start}–{end} of {total}
          </p>
        ) : null}
        {!loading ? <Pager page={page} pages={pages} onPage={goToPage} /> : null}
      </main>
    </Shell>
  );
}
