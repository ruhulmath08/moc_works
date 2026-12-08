import { useEffect, useState } from "react";
import { useNavigate, useSearchParams } from "react-router-dom";
import Brand from "../components/Brand.jsx";
import { API_BASE, messageFrom, readJson, saveSession } from "../session.js";

const startedCodes = new Set();

export default function Handoff() {
  const navigate = useNavigate();
  const [params] = useSearchParams();
  const [status, setStatus] = useState("Signing you in…");

  useEffect(() => {
    document.title = "Opening Moc Works…";
    const code = (params.get("code") || "").trim();
    if (!code) {
      setStatus("This sign-in link is missing a code.");
      return undefined;
    }
    if (startedCodes.has(code)) {
      return undefined;
    }
    startedCodes.add(code);

    let active = true;
    async function exchange() {
      try {
        const response = await fetch(`${API_BASE}/api/v1/auth/handoff`, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ code }),
        });
        const payload = await readJson(response);
        if (!response.ok || !payload?.access_token) {
          startedCodes.delete(code);
          if (active) {
            setStatus(messageFrom(payload) || "This sign-in link is invalid or expired.");
          }
          return;
        }
        saveSession(payload);
        navigate("/videos", { replace: true });
      } catch {
        startedCodes.delete(code);
        if (active) {
          setStatus("Cannot reach the API. Start it and open this link again.");
        }
      }
    }

    exchange();
    return () => {
      active = false;
    };
  }, [navigate, params]);

  return (
    <main className="shell">
      <section className="card">
        <div className="intro">
          <Brand />
          <div>
            <h1>Opening your library.</h1>
            <p>A partner app asked Moc Works to sign you in without a password form.</p>
          </div>
        </div>
        <div className="form-wrap">
          <p className="message" role="status">
            {status}
          </p>
        </div>
      </section>
    </main>
  );
}
