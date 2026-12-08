import { Link } from "react-router-dom";
import { formatClock, formatPlays } from "../format.js";
import { toggleWatchLater, useWatchLater } from "../watchLater.js";

export default function VideoCard({ video }) {
  const saved = useWatchLater().includes(video.id);

  return (
    <article className="video-card">
      <Link className="thumb-link" to={`/watch/${video.id}`}>
        <div className="thumb">
          <img src={video.thumbnail_url} alt="" />
          <span className="thumb-time">{formatClock(video.duration_seconds)}</span>
        </div>
      </Link>
      <div className="card-copy">
        <Link to={`/watch/${video.id}`}>
          <h2>{video.title}</h2>
        </Link>
        <p className="card-meta">
          {video.category} · {formatPlays(video.view_count)}
        </p>
        <p className="card-caption">{video.caption}</p>
        <button
          className="later-button"
          type="button"
          aria-pressed={saved}
          onClick={() => toggleWatchLater(video.id)}
        >
          {saved ? "Saved" : "Watch later"}
        </button>
      </div>
    </article>
  );
}
