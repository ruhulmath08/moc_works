/// Detects the Moc Works web login route (`/`).
///
/// Session expiry in the web app does `window.location.replace("/")`.
bool isMocWorksLoginUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return false;

  final path = uri.path;
  return path.isEmpty || path == '/';
}
