export function formatClock(total) {
  if (!Number.isFinite(total)) {
    return "0:00";
  }
  const seconds = Math.max(0, Math.round(total));
  const hours = Math.floor(seconds / 3600);
  const minutes = Math.floor((seconds % 3600) / 60);
  const remainder = seconds % 60;
  if (hours) {
    return `${hours}:${String(minutes).padStart(2, "0")}:${String(remainder).padStart(2, "0")}`;
  }
  return `${minutes}:${String(remainder).padStart(2, "0")}`;
}

export function formatLong(total) {
  if (!Number.isFinite(total)) {
    return "";
  }
  const seconds = Math.max(0, Math.round(total));
  const minutes = Math.floor(seconds / 60);
  const remainder = seconds % 60;
  if (minutes && remainder) {
    return `${minutes} min ${remainder} sec`;
  }
  if (minutes) {
    return `${minutes} min`;
  }
  return `${remainder} sec`;
}

export function formatPlays(count) {
  return count === 1 ? "1 play" : `${count} plays`;
}
