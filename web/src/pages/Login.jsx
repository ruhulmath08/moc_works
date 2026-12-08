import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import Brand from "../components/Brand.jsx";
import { API_BASE, messageFrom, readJson, saveSession } from "../session.js";

export default function Login() {
  const navigate = useNavigate();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [notice, setNotice] = useState(readNotice);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    document.title = "Log in · Moc Works";
  }, []);

  async function onSubmit(event) {
    event.preventDefault();
    setNotice({ message: "", kind: "" });
    setBusy(true);
    try {
      const response = await fetch(`${API_BASE}/api/v1/auth/login`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email: email.trim(), password }),
      });
      const payload = await readJson(response);
      if (!response.ok) {
        setNotice({ message: messageFrom(payload), kind: "error" });
        return;
      }
      saveSession(payload);
      navigate("/videos");
    } catch {
      setNotice({
        message: "Cannot reach the API. Start it on port 8000 and try again.",
        kind: "error",
      });
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="shell">
      <section className="card">
        <div className="intro">
          <Brand />
          <div>
            <h1>Welcome back.</h1>
            <p>Log in with the email and password on your account.</p>
          </div>
        </div>
        <div className="form-wrap">
          <form onSubmit={onSubmit}>
            <label className="field">
              <span>Email</span>
              <input
                type="email"
                name="email"
                autoComplete="email"
                required
                value={email}
                onChange={(event) => setEmail(event.target.value)}
              />
            </label>
            <label className="field">
              <span>Password</span>
              <input
                type="password"
                name="password"
                autoComplete="current-password"
                minLength={1}
                maxLength={72}
                required
                value={password}
                onChange={(event) => setPassword(event.target.value)}
              />
            </label>
            <p className={notice.kind ? `message ${notice.kind}` : "message"} role="status">
              {notice.message}
            </p>
            <button className="button" type="submit" disabled={busy}>
              {busy ? "Logging in…" : "Log in"}
            </button>
          </form>
          <p className="switch">
            New here? <Link to="/signup">Create an account</Link>
          </p>
        </div>
      </section>
    </main>
  );
}

function readNotice() {
  const flash = sessionStorage.getItem("moc_flash");
  const notice = sessionStorage.getItem("moc_notice");
  sessionStorage.removeItem("moc_flash");
  sessionStorage.removeItem("moc_notice");
  if (flash) {
    return { message: flash, kind: "ok" };
  }
  if (notice) {
    return { message: notice, kind: "error" };
  }
  return { message: "", kind: "" };
}
