import { useNavigate } from "react-router-dom";
import { clearSession, stopSessionWatch } from "../session.js";

export default function AccountBar({ user }) {
  const navigate = useNavigate();
  const name = user?.fullname || "";

  function logout() {
    stopSessionWatch();
    clearSession();
    navigate("/");
  }

  return (
    <div className="who">
      {user?.image_url ? (
        <img src={user.image_url} alt="" />
      ) : (
        <span className="avatar-fallback" aria-hidden="true">
          {initial(name)}
        </span>
      )}
      <span className="who-name">{name}</span>
      <button className="logout" type="button" onClick={logout}>
        Log out
      </button>
    </div>
  );
}

function initial(name) {
  const first = name.trim().split(/\s+/)[0] || "M";
  return first.slice(0, 1).toUpperCase();
}
