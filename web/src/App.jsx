import { Navigate, Route, Routes } from "react-router-dom";
import Handoff from "./pages/Handoff.jsx";
import Login from "./pages/Login.jsx";
import Signup from "./pages/Signup.jsx";
import Videos from "./pages/Videos.jsx";
import Watch from "./pages/Watch.jsx";
import WatchLater from "./pages/WatchLater.jsx";
import { loadSession } from "./session.js";

function RequireAuth({ children }) {
  const session = loadSession();
  if (!session?.accessToken) {
    return <Navigate to="/" replace />;
  }
  return children;
}

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<Login />} />
      <Route path="/signup" element={<Signup />} />
      <Route path="/handoff" element={<Handoff />} />
      <Route
        path="/videos"
        element={
          <RequireAuth>
            <Videos />
          </RequireAuth>
        }
      />
      <Route
        path="/watch-later"
        element={
          <RequireAuth>
            <WatchLater />
          </RequireAuth>
        }
      />
      <Route
        path="/watch/:videoId"
        element={
          <RequireAuth>
            <Watch />
          </RequireAuth>
        }
      />
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
