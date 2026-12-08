import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import Brand from "../components/Brand.jsx";
import { API_BASE, messageFrom, readJson } from "../session.js";

const ALLOWED_TYPES = new Set(["image/jpeg", "image/png", "image/gif", "image/webp"]);

export default function Signup() {
  const navigate = useNavigate();
  const [fullname, setFullname] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [address, setAddress] = useState("");
  const [image, setImage] = useState(null);
  const [previewUrl, setPreviewUrl] = useState("");
  const [notice, setNotice] = useState({ message: "", kind: "" });
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    document.title = "Sign up · Moc Works";
  }, []);

  useEffect(() => {
    if (!image) {
      setPreviewUrl("");
      return undefined;
    }
    const url = URL.createObjectURL(image);
    setPreviewUrl(url);
    return () => URL.revokeObjectURL(url);
  }, [image]);

  async function onSubmit(event) {
    event.preventDefault();
    setNotice({ message: "", kind: "" });
    if (!fullname.trim() || !address.trim()) {
      setNotice({ message: "Full name and address are required.", kind: "error" });
      return;
    }
    const problem = imageProblem(image);
    if (problem) {
      setNotice({ message: problem, kind: "error" });
      return;
    }

    const body = new FormData();
    body.append("email", email.trim());
    body.append("password", password);
    body.append("fullname", fullname.trim());
    body.append("address", address.trim());
    body.append("image", image);

    setBusy(true);
    try {
      const response = await fetch(`${API_BASE}/api/v1/auth/signup`, {
        method: "POST",
        body,
      });
      const payload = await readJson(response);
      if (!response.ok) {
        setNotice({ message: messageFrom(payload), kind: "error" });
        return;
      }
      sessionStorage.setItem("moc_flash", "Account created. Log in to continue.");
      navigate("/");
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
            <h1>Create an account.</h1>
            <p>Add your name, address, and a profile image to get started.</p>
          </div>
        </div>
        <div className="form-wrap">
          <form onSubmit={onSubmit}>
            <label className="field">
              <span>Full name</span>
              <input
                type="text"
                name="fullname"
                autoComplete="name"
                maxLength={200}
                required
                value={fullname}
                onChange={(event) => setFullname(event.target.value)}
              />
            </label>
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
                autoComplete="new-password"
                minLength={8}
                maxLength={72}
                required
                value={password}
                onChange={(event) => setPassword(event.target.value)}
              />
            </label>
            <label className="field">
              <span>Address</span>
              <textarea
                name="address"
                autoComplete="street-address"
                maxLength={500}
                required
                value={address}
                onChange={(event) => setAddress(event.target.value)}
              />
            </label>
            <label className="upload">
              <input
                type="file"
                name="image"
                accept="image/jpeg,image/png,image/gif,image/webp"
                required
                onChange={(event) => setImage(event.target.files?.[0] || null)}
              />
              {previewUrl ? (
                <img className="upload-preview" src={previewUrl} alt="" />
              ) : (
                <span className="upload-preview upload-placeholder" aria-hidden="true">
                  +
                </span>
              )}
              <span className="upload-copy">
                <strong>Profile image</strong>
                <span>{image ? image.name : "JPEG, PNG, GIF, or WebP. Up to 5 MB."}</span>
              </span>
            </label>
            <p className={notice.kind ? `message ${notice.kind}` : "message"} role="status">
              {notice.message}
            </p>
            <button className="button" type="submit" disabled={busy}>
              {busy ? "Creating account…" : "Create account"}
            </button>
          </form>
          <p className="switch">
            Already have an account? <Link to="/">Log in</Link>
          </p>
        </div>
      </section>
    </main>
  );
}

function imageProblem(file) {
  if (!file) {
    return "Choose a profile image.";
  }
  const extensionOk = /\.(jpe?g|png|gif|webp)$/i.test(file.name);
  if (file.type && !ALLOWED_TYPES.has(file.type) && !extensionOk) {
    return "Image must be a JPEG, PNG, GIF, or WebP file.";
  }
  if (file.size > 5 * 1024 * 1024) {
    return "Image must be 5 MB or smaller.";
  }
  return "";
}
