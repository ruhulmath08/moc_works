/** Same host as the page so Android emulator WebViews (10.0.2.2) reach the host API. */
export const API_BASE = (() => {
  if (typeof window !== "undefined") {
    const host = window.location.hostname;
    if (host && host !== "localhost") {
      return `http://${host}:8000`;
    }
  }
  return "http://127.0.0.1:8000";
})();

const STORAGE_KEY = "moc_session";

let sessionTimer = 0;

export function messageFrom(payload) {
  const detail = payload?.detail;
  if (typeof detail === "string") {
    return detail;
  }
  if (Array.isArray(detail)) {
    return detail
      .map((item) => {
        const field = Array.isArray(item.loc) ? item.loc.at(-1) : "";
        const label = field && field !== "body" ? `${field}: ` : "";
        return `${label}${item.msg}`;
      })
      .join(" ");
  }
  return "Something went wrong. Please try again.";
}

export function saveSession(tokens) {
  sessionStorage.setItem(
    STORAGE_KEY,
    JSON.stringify({
      accessToken: tokens.access_token,
      refreshToken: tokens.refresh_token,
      tokenType: tokens.token_type || "bearer",
      sessionDurationMinutes: tokens.session_duration_minutes,
    }),
  );
}

export function loadSession() {
  const raw = sessionStorage.getItem(STORAGE_KEY);
  if (!raw) {
    return null;
  }
  try {
    return JSON.parse(raw);
  } catch {
    return null;
  }
}

export function clearSession() {
  sessionStorage.removeItem(STORAGE_KEY);
}

export function endSession(message) {
  document.querySelectorAll("video").forEach((video) => {
    video.pause();
  });
  clearSession();
  if (message) {
    sessionStorage.setItem("moc_notice", message);
  }
  window.location.replace("/");
}

export function stopSessionWatch() {
  window.clearTimeout(sessionTimer);
  sessionTimer = 0;
}

export function startSessionWatch() {
  stopSessionWatch();
  const session = loadSession();
  if (!session?.accessToken) {
    window.location.replace("/");
    return;
  }
  const expiresAt = accessTokenExpiresAt(session.accessToken);
  if (expiresAt == null) {
    return;
  }
  const remaining = expiresAt - Date.now();
  if (remaining <= 0) {
    endSession("Your session expired. Log in again.");
    return;
  }
  sessionTimer = window.setTimeout(() => {
    endSession("Your session expired. Log in again.");
  }, remaining);
}

export function sessionIsCurrent() {
  const session = loadSession();
  if (!session?.accessToken) {
    return false;
  }
  const expiresAt = accessTokenExpiresAt(session.accessToken);
  return expiresAt != null && expiresAt > Date.now();
}

export async function readJson(response) {
  try {
    return await response.json();
  } catch {
    return null;
  }
}

export async function apiFetch(path, options = {}) {
  const session = loadSession();
  if (!session?.accessToken) {
    window.location.replace("/");
    return null;
  }
  const headers = new Headers(options.headers || {});
  headers.set("Authorization", `Bearer ${session.accessToken}`);
  const response = await fetch(`${API_BASE}${path}`, { ...options, headers });
  if (response.status === 401) {
    clearSession();
    window.location.replace("/");
    return null;
  }
  return response;
}

function accessTokenExpiresAt(accessToken) {
  try {
    const payload = JSON.parse(decodeBase64Url(accessToken.split(".")[1]));
    return typeof payload.exp === "number" ? payload.exp * 1000 : null;
  } catch {
    return null;
  }
}

function decodeBase64Url(value) {
  const normalized = value.replace(/-/g, "+").replace(/_/g, "/");
  const padded = normalized.padEnd(
    normalized.length + ((4 - (normalized.length % 4)) % 4),
    "=",
  );
  return atob(padded);
}
