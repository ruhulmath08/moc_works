import { useEffect, useState } from "react";
import { apiFetch, readJson } from "../session.js";

export function useAccount() {
  const [user, setUser] = useState(null);
  const [error, setError] = useState("");

  useEffect(() => {
    let cancelled = false;
    apiFetch("/api/v1/auth/me")
      .then(async (response) => {
        if (!response?.ok || cancelled) {
          return;
        }
        const payload = await readJson(response);
        if (!cancelled && payload) {
          setUser(payload);
        }
      })
      .catch(() => {
        if (!cancelled) {
          setError("Cannot reach the API. Start it on port 8000 and try again.");
        }
      });
    return () => {
      cancelled = true;
    };
  }, []);

  return { user, error };
}

export function useDashboardScreen(title) {
  useEffect(() => {
    document.title = title;
    document.documentElement.classList.add("is-dashboard");
    return () => {
      document.documentElement.classList.remove("is-dashboard");
    };
  }, [title]);
}
