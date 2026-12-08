import { useEffect, useId, useRef, useState } from "react";
import { NavLink, useLocation, useNavigate, useSearchParams } from "react-router-dom";
import { clearSession, stopSessionWatch } from "../session.js";
import { useAccount, useDashboardScreen } from "./useAccount.js";

export default function Shell({ title, children }) {
  const { user } = useAccount();
  const navigate = useNavigate();
  const location = useLocation();
  const [params] = useSearchParams();
  const [query, setQuery] = useState(params.get("q") || "");
  const searchInput = useRef(null);
  const headerRef = useRef(null);
  const [navOpen, setNavOpen] = useState(() => window.matchMedia("(min-width: 1100px)").matches);
  const [panel, setPanel] = useState("");
  const searchId = useId();
  useDashboardScreen(title);

  useEffect(() => {
    setQuery(params.get("q") || "");
  }, [params]);

  useEffect(() => {
    const header = headerRef.current;
    if (!header) {
      return undefined;
    }
    const apply = () => {
      header.parentElement?.style.setProperty("--yt-header-h", `${header.offsetHeight}px`);
    };
    apply();
    const observer = new ResizeObserver(apply);
    observer.observe(header);
    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    if (window.matchMedia("(max-width: 1099px)").matches) {
      setNavOpen(false);
    }
    setPanel("");
  }, [location.pathname]);

  useEffect(() => {
    if (panel !== "notes" && panel !== "account") {
      return undefined;
    }
    function onPointerDown(event) {
      if (!event.target.closest(".yt-end")) {
        setPanel("");
      }
    }
    document.addEventListener("pointerdown", onPointerDown);
    return () => document.removeEventListener("pointerdown", onPointerDown);
  }, [panel]);

  useEffect(() => {
    function onKey(event) {
      if (event.key === "Escape") {
        setPanel("");
        if (window.matchMedia("(max-width: 1099px)").matches) {
          setNavOpen(false);
        }
      }
    }
    document.addEventListener("keydown", onKey);
    return () => document.removeEventListener("keydown", onKey);
  }, []);

  function search(event) {
    event.preventDefault();
    const next = query.trim();
    navigate(next ? `/videos?q=${encodeURIComponent(next)}` : "/videos");
    setPanel("");
  }

  function clearSearch() {
    setQuery("");
    if (params.get("q")) {
      navigate("/videos");
    }
    searchInput.current?.focus();
  }

  function logout() {
    stopSessionWatch();
    clearSession();
    navigate("/");
  }

  return (
    <div className={`app-shell${navOpen ? " nav-open" : ""}`}>
      <header className="yt-header" ref={headerRef}>
        <div className="yt-start">
          <button
            className="icon-hit"
            type="button"
            aria-label={navOpen ? "Hide menu" : "Show menu"}
            aria-expanded={navOpen}
            onClick={() => setNavOpen((open) => !open)}
          >
            <MenuIcon />
          </button>
          <NavLink className="yt-logo" to="/videos" aria-label="Moc Works home">
            <span className="logo" aria-hidden="true" />
            <span>Moc Works</span>
          </NavLink>
        </div>
        <form className={query ? "yt-search has-query" : "yt-search"} role="search" onSubmit={search}>
          <label className="sr-only" htmlFor={searchId}>
            Search
          </label>
          <div className="yt-search-field">
            <input
              id={searchId}
              ref={searchInput}
              type="search"
              placeholder="Search"
              value={query}
              onChange={(event) => setQuery(event.target.value)}
            />
            {query ? (
              <button className="yt-clear" type="button" aria-label="Clear search" onClick={clearSearch}>
                <ClearIcon />
              </button>
            ) : null}
          </div>
          <button className="yt-search-submit" type="submit" aria-label="Search">
            <SearchIcon />
          </button>
        </form>
        <div className="yt-end">
          <button className="yt-upload" type="button" aria-label="Upload video" onClick={() => setPanel("upload")}>
            <PlusIcon />
            <span>Upload video</span>
          </button>
          <button
            className="icon-hit"
            type="button"
            aria-label="Notifications"
            aria-expanded={panel === "notes"}
            onClick={() => setPanel((current) => (current === "notes" ? "" : "notes"))}
          >
            <BellIcon />
          </button>
          <button
            className="avatar-hit"
            type="button"
            aria-label="Account menu"
            aria-expanded={panel === "account"}
            onClick={() => setPanel((current) => (current === "account" ? "" : "account"))}
          >
            {user?.image_url ? <img src={user.image_url} alt="" /> : <span>{initial(user?.fullname)}</span>}
          </button>
          {panel === "notes" ? (
            <div className="yt-pop" role="dialog" aria-label="Notifications">
              <strong>Notifications</strong>
              <p>No new notifications.</p>
            </div>
          ) : null}
          {panel === "account" ? (
            <div className="yt-pop" role="menu" aria-label="Account">
              <strong>{user?.fullname || "Account"}</strong>
              <button type="button" role="menuitem" onClick={logout}>
                Log out
              </button>
            </div>
          ) : null}
        </div>
      </header>
      <div className="yt-body">
        <button className="yt-scrim" type="button" aria-label="Close menu" onClick={() => setNavOpen(false)} />
        <nav className="yt-side" aria-label="Main" aria-hidden={!navOpen}>
          <NavLink className="side-link" to="/videos" end>
            <HomeIcon />
            <span>Home</span>
          </NavLink>
          <NavLink className="side-link" to="/watch-later">
            <ClockIcon />
            <span>Watch Later</span>
          </NavLink>
        </nav>
        <div className="yt-content">{children}</div>
      </div>
      {panel === "upload" ? (
        <div className="modal-scrim" role="presentation" onClick={() => setPanel("")}>
          <div
            className="modal"
            role="dialog"
            aria-modal="true"
            aria-labelledby="upload-title"
            onClick={(event) => event.stopPropagation()}
          >
            <h2 id="upload-title">Upload video</h2>
            <p>Uploading a new video is not available in this library. Choose a video from Home to play it.</p>
            <button className="modal-close" type="button" onClick={() => setPanel("")}>
              Close
            </button>
          </div>
        </div>
      ) : null}
    </div>
  );
}

function initial(name) {
  const first = (name || "M").trim().split(/\s+/)[0];
  return first.slice(0, 1).toUpperCase();
}

function MenuIcon() {
  return (
    <svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true">
      <path fill="currentColor" d="M4 7h16v1.8H4V7zm0 4.6h16v1.8H4v-1.8zM4 16.2h16V18H4v-1.8z" />
    </svg>
  );
}

function SearchIcon() {
  return (
    <svg width="24" height="24" viewBox="0 0 24 24" aria-hidden="true">
      <path
        fill="currentColor"
        d="M15.5 14h-.8l-.3-.3a6.5 6.5 0 1 0-.7.7l.3.3v.8l5 5 1.5-1.5-5-5zm-6 0a4.5 4.5 0 1 1 0-9 4.5 4.5 0 0 1 0 9z"
      />
    </svg>
  );
}

function ClearIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" aria-hidden="true">
      <path
        fill="currentColor"
        d="M12 10.6 6.8 5.4 5.4 6.8 10.6 12l-5.2 5.2 1.4 1.4 5.2-5.2 5.2 5.2 1.4-1.4-5.2-5.2 5.2-5.2-1.4-1.4L12 10.6z"
      />
    </svg>
  );
}

function PlusIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" aria-hidden="true">
      <path fill="currentColor" d="M11 5h2v6h6v2h-6v6h-2v-6H5v-2h6V5z" />
    </svg>
  );
}

function BellIcon() {
  return (
    <svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true">
      <path
        fill="currentColor"
        d="M12 22a2.2 2.2 0 0 0 2.1-1.6H9.9A2.2 2.2 0 0 0 12 22zm7-6V11a7 7 0 0 0-5-6.7V3.5a2 2 0 1 0-4 0v.8A7 7 0 0 0 5 11v5l-1.6 1.6v.9h17.2v-.9L19 16z"
      />
    </svg>
  );
}

function HomeIcon() {
  return (
    <svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true">
      <path fill="currentColor" d="M12 4.2 4 10.4V20h5.2v-5.2h5.6V20H20v-9.6L12 4.2z" />
    </svg>
  );
}

function ClockIcon() {
  return (
    <svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true">
      <path
        fill="currentColor"
        d="M12 4a8 8 0 1 0 .01 16.01A8 8 0 0 0 12 4zm.9 8.4 3.2 1.9-.9 1.5-4.1-2.4V7.5h1.8v4.9z"
      />
    </svg>
  );
}
