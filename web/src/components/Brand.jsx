import { Link } from "react-router-dom";

export default function Brand({ to }) {
  const mark = (
    <>
      <span className="logo" aria-hidden="true" />
      <span className="brand-name">Moc Works</span>
    </>
  );
  if (to) {
    return (
      <Link className="brand" to={to}>
        {mark}
      </Link>
    );
  }
  return <p className="brand">{mark}</p>;
}
