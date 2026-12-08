import { useEffect, useRef, useState } from "react";
import { useParams, useSearchParams } from "react-router-dom";
import Shell from "../components/Shell.jsx";
import VideoCard from "../components/VideoCard.jsx";
import { formatClock, formatLong, formatPlays } from "../format.js";
import {
  apiFetch,
  readJson,
  sessionIsCurrent,
  startSessionWatch,
  stopSessionWatch,
} from "../session.js";
import { toggleWatchLater, useWatchLater } from "../watchLater.js";

const RATES = [0.5, 1, 1.25, 1.5, 2];

export default function Watch() {
  const { videoId } = useParams();
  const [searchParams, setSearchParams] = useSearchParams();
  const saved = useWatchLater().includes(videoId);
  const videoRef = useRef(null);
  const playerRef = useRef(null);
  const scrubbing = useRef(false);
  const counted = useRef(false);
  const hideTimer = useRef(0);
  const stopOnExpiry = useRef(null);
  const [detail, setDetail] = useState(null);
  const [more, setMore] = useState([]);
  const [status, setStatus] = useState("");
  const [policy, setPolicy] = useState("");
  const [selectedStop, setSelectedStop] = useState(null);
  const [playing, setPlaying] = useState(false);
  const [showControls, setShowControls] = useState(true);
  const [speedOpen, setSpeedOpen] = useState(false);
  const [rate, setRate] = useState(1);
  const [muted, setMuted] = useState(false);
  const [volume, setVolume] = useState(1);
  const [seek, setSeek] = useState(0);
  const [clock, setClock] = useState("0:00 / 0:00");
  const [lengthLabel, setLengthLabel] = useState("");
  const [plays, setPlays] = useState("");

  useEffect(() => {
    counted.current = false;
    stopOnExpiry.current = null;
    setSelectedStop(null);
    setPolicy("");
    setDetail(null);
    setStatus("");
    let cancelled = false;

    async function load() {
      if (!videoId) {
        setStatus("Choose a video from the list.");
        return;
      }
      try {
        const [detailResponse, listResponse] = await Promise.all([
          apiFetch(`/api/v1/videos/${encodeURIComponent(videoId)}`),
          apiFetch("/api/v1/videos?page_size=8"),
        ]);
        if (!detailResponse || cancelled) {
          return;
        }
        const next = await readJson(detailResponse);
        if (cancelled) {
          return;
        }
        if (!detailResponse.ok || !next) {
          setStatus("That video could not be found.");
          return;
        }
        setDetail(next);
        setLengthLabel(formatLong(next.duration_seconds));
        setPlays(formatPlays(next.view_count));
        if (videoRef.current) {
          videoRef.current.poster = next.thumbnail_url || "";
          videoRef.current.src = next.video_url;
        }
        const playback = searchParams.get("playback");
        if (playback === "continue" || playback === "stop") {
          await choosePlayback(playback);
        }
        if (listResponse?.ok && !cancelled) {
          const list = await readJson(listResponse);
          setMore((list?.videos || []).filter((item) => item.id !== next.id));
        }
      } catch {
        if (!cancelled) {
          setStatus("Cannot reach the API. Start it on port 8000 and try again.");
        }
      }
    }

    load();
    return () => {
      cancelled = true;
      stopSessionWatch();
    };
    // The playback query is read once when the video changes.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [videoId]);

  useEffect(() => {
    const video = videoRef.current;
    if (!video) {
      return undefined;
    }

    function onPlay() {
      setPlaying(true);
      revealControls();
    }
    function onPause() {
      setPlaying(false);
      revealControls();
    }
    function onTime() {
      if (scrubbing.current || !video.duration) {
        return;
      }
      setSeek(Math.round((video.currentTime / video.duration) * 1000));
      setClock(`${formatClock(video.currentTime)} / ${formatClock(video.duration)}`);
    }
    function onMeta() {
      setClock(`${formatClock(0)} / ${formatClock(video.duration)}`);
      setLengthLabel(formatLong(video.duration));
    }
    function onError() {
      setStatus("This video could not be played.");
    }
    function onPlaying() {
      countPlay();
    }

    video.addEventListener("play", onPlay);
    video.addEventListener("pause", onPause);
    video.addEventListener("ended", onPause);
    video.addEventListener("timeupdate", onTime);
    video.addEventListener("loadedmetadata", onMeta);
    video.addEventListener("error", onError);
    video.addEventListener("playing", onPlaying);
    return () => {
      video.removeEventListener("play", onPlay);
      video.removeEventListener("pause", onPause);
      video.removeEventListener("ended", onPause);
      video.removeEventListener("timeupdate", onTime);
      video.removeEventListener("loadedmetadata", onMeta);
      video.removeEventListener("error", onError);
      video.removeEventListener("playing", onPlaying);
    };
  }, [detail]);

  useEffect(() => {
    function onKey(event) {
      if (event.target.closest("input, select, textarea")) {
        return;
      }
      const video = videoRef.current;
      if (!video) {
        return;
      }
      if (event.code === "Space") {
        event.preventDefault();
        togglePlay();
      } else if (event.code === "ArrowRight") {
        video.currentTime = Math.min(video.duration || 0, video.currentTime + 5);
      } else if (event.code === "ArrowLeft") {
        video.currentTime = Math.max(0, video.currentTime - 5);
      } else if (event.key === "f") {
        toggleFullscreen();
      } else if (event.key === "m") {
        toggleMute();
      }
    }
    function onClick(event) {
      if (!event.target.closest(".speed")) {
        setSpeedOpen(false);
      }
    }
    document.addEventListener("keydown", onKey);
    document.addEventListener("click", onClick);
    return () => {
      document.removeEventListener("keydown", onKey);
      document.removeEventListener("click", onClick);
      window.clearTimeout(hideTimer.current);
    };
  }, []);

  function revealControls() {
    setShowControls(true);
    window.clearTimeout(hideTimer.current);
    const video = videoRef.current;
    if (video && !video.paused) {
      hideTimer.current = window.setTimeout(() => setShowControls(false), 2500);
    }
  }

  function togglePlay() {
    const video = videoRef.current;
    if (!video) {
      return;
    }
    if (stopOnExpiry.current == null) {
      setStatus("Choose keep playing or stop playback before you start the video.");
      return;
    }
    if (video.paused) {
      video.play().catch(() => setStatus("This video could not be played."));
      return;
    }
    video.pause();
  }

  function toggleFullscreen() {
    const player = playerRef.current;
    const video = videoRef.current;
    if (document.fullscreenElement) {
      document.exitFullscreen();
      return;
    }
    const request = player?.requestFullscreen?.bind(player) || video?.webkitEnterFullscreen?.bind(video);
    request?.();
  }

  function toggleMute() {
    const video = videoRef.current;
    if (!video) {
      return;
    }
    video.muted = !video.muted;
    setMuted(video.muted || video.volume === 0);
  }

  function onVolume(event) {
    const video = videoRef.current;
    const next = Number(event.target.value);
    setVolume(next);
    if (!video) {
      return;
    }
    video.volume = next;
    video.muted = next === 0;
    setMuted(next === 0);
  }

  function onSeek(event) {
    const video = videoRef.current;
    scrubbing.current = true;
    const value = Number(event.target.value);
    setSeek(value);
    const next = (value / 1000) * (video?.duration || 0);
    setClock(`${formatClock(next)} / ${formatClock(video?.duration)}`);
    if (video) {
      video.currentTime = next;
    }
  }

  async function countPlay() {
    if (counted.current || !videoId) {
      return;
    }
    counted.current = true;
    if (!sessionIsCurrent()) {
      return;
    }
    const response = await apiFetch(`/api/v1/videos/${encodeURIComponent(videoId)}/views`, {
      method: "POST",
    });
    if (!response?.ok) {
      return;
    }
    const payload = await readJson(response);
    if (payload) {
      setPlays(formatPlays(payload.view_count));
    }
  }

  async function choosePlayback(mode) {
    const response = await apiFetch(`/api/v1/videos/${encodeURIComponent(videoId)}/playback/${mode}`, {
      method: "POST",
    });
    if (!response) {
      return;
    }
    const payload = await readJson(response);
    if (!response.ok || !payload) {
      setStatus("Playback could not be started.");
      return;
    }
    const stop = payload.stop_on_access_token_expiry;
    stopOnExpiry.current = stop;
    setSelectedStop(stop);
    const minutes = payload.access_token_expire_minutes;
    setPolicy(
      stop
        ? `This playback stops when the ${minutes}-minute access token expires.`
        : `This playback keeps going after the ${minutes}-minute access token expires.`,
    );
    setStatus("");
    if (stop) {
      startSessionWatch();
    } else {
      stopSessionWatch();
    }
    setSearchParams({ playback: mode });
  }

  const playerClass = `player${playing ? " playing" : ""}${showControls || !playing ? " show-controls" : ""}`;

  return (
    <Shell title={detail ? `${detail.title} · Moc Works` : "Video · Moc Works"}>
    <main className="page watch-layout">
      <div className="watch-main">
      <div className="stage">
      <section
        className={playerClass}
        ref={playerRef}
        onPointerMove={revealControls}
        onPointerDown={revealControls}
      >
        <video ref={videoRef} playsInline preload="metadata" />
        <button className="hit" type="button" aria-label="Play or pause" onClick={togglePlay} />
        <span className="center-play" aria-hidden="true" />
        <div className="controls">
          <input
            className="seek"
            type="range"
            min="0"
            max="1000"
            value={seek}
            aria-label="Seek"
            onChange={onSeek}
            onPointerUp={() => {
              scrubbing.current = false;
            }}
          />
          <div className="control-row">
          <button className="icon-button" type="button" aria-label="Play or pause" onClick={togglePlay}>
            <svg className="icon-play" width="18" height="18" viewBox="0 0 18 18" aria-hidden="true">
              <path fill="currentColor" d="M4 2.5v13l12-6.5L4 2.5z" />
            </svg>
            <svg className="icon-pause" width="18" height="18" viewBox="0 0 18 18" aria-hidden="true">
              <path fill="currentColor" d="M4 2h3.5v14H4V2zm6.5 0H14v14h-3.5V2z" />
            </svg>
          </button>
          <span className="time">{clock}</span>
          <div className="speed">
            <button
              className="speed-button"
              type="button"
              aria-label="Playback speed"
              onClick={() => setSpeedOpen((open) => !open)}
            >
              {rate === 1 ? "1x" : `${rate}x`}
            </button>
            <div className="speed-menu" hidden={!speedOpen}>
              {RATES.map((item) => (
                <button
                  key={item}
                  type="button"
                  aria-checked={item === rate}
                  onClick={() => {
                    const video = videoRef.current;
                    if (video) {
                      video.playbackRate = item;
                    }
                    setRate(item);
                    setSpeedOpen(false);
                  }}
                >
                  {item}x
                </button>
              ))}
            </div>
          </div>
          <button className="icon-button" type="button" aria-label={muted ? "Unmute" : "Mute"} onClick={toggleMute}>
            {muted ? (
              <svg width="18" height="18" viewBox="0 0 18 18" aria-hidden="true">
                <path fill="currentColor" d="M3 7h2.5L9 4.2v9.6L5.5 11H3V7zm9.2.2 2.3 2.3 2.3-2.3 1 1-2.3 2.3 2.3 2.3-1 1-2.3-2.3-2.3 2.3-1-1 2.3-2.3-2.3-2.3 1-1z" />
              </svg>
            ) : (
              <svg width="18" height="18" viewBox="0 0 18 18" aria-hidden="true">
                <path fill="currentColor" d="M3 7h2.5L9 4.2v9.6L5.5 11H3V7zm8 2a2.5 2.5 0 0 0-1-2v4a2.5 2.5 0 0 0 1-2zm1.2-3.6A4.5 4.5 0 0 1 14 9a4.5 4.5 0 0 1-1.8 3.6l-.9-1A3.2 3.2 0 0 0 12.5 9a3.2 3.2 0 0 0-1.2-2.6l.9-1z" />
              </svg>
            )}
          </button>
          <input
            className="volume"
            type="range"
            min="0"
            max="1"
            step="0.05"
            value={volume}
            aria-label="Volume"
            onChange={onVolume}
          />
          <button className="icon-button" type="button" aria-label="Full screen" onClick={toggleFullscreen}>
            <svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true">
              <path
                fill="currentColor"
                d="M2 6V2h4v2H4v2H2zm8-4h4v4h-2V4h-2V2zM4 12h2v2H2v-4h2v2zm8 0h2v-2h-2v2zm2 2h-4v-2h2v-2h2v4z"
              />
            </svg>
          </button>
          </div>
        </div>
      </section>
      </div>
      <div className="playback">
      <div className="playback-choices" role="group" aria-label="Session behavior">
        <button
          className="text-button choice"
          type="button"
          aria-pressed={selectedStop === false}
          onClick={() => choosePlayback("continue")}
        >
          Keep playing
        </button>
        <button
          className="text-button choice"
          type="button"
          aria-pressed={selectedStop === true}
          onClick={() => choosePlayback("stop")}
        >
          Stop playback
        </button>
      </div>
      <p className="meta">{policy || "Choose whether playback continues after your access token expires."}</p>
      </div>
      {status ? (
        <p className="banner" role="status">
          {status}
        </p>
      ) : null}
      <section className="watch-copy">
        <div className="watch-heading">
          <h1>{detail?.title || "Loading video…"}</h1>
          <button className="later-button" type="button" aria-pressed={saved} onClick={() => toggleWatchLater(videoId)}>
            {saved ? "Saved to Watch Later" : "Save to Watch Later"}
          </button>
        </div>
        <div className="chips">
          {detail?.category ? <span className="chip">{detail.category}</span> : null}
          {detail?.is_new ? <span className="chip">New</span> : null}
        </div>
        <p className="meta">
          {lengthLabel} · {plays}
        </p>
        <p>{detail?.description}</p>
      </section>
      </div>
      <section className="more">
        <h2>More videos</h2>
        <div className="grid">
          {more.map((video) => (
            <VideoCard key={video.id} video={video} />
          ))}
        </div>
      </section>
    </main>
    </Shell>
  );
}
