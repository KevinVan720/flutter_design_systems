import 'dart:ui_web' as ui_web;

/// The address of a link on the web, as the browser shows it: a route of the
/// app may get a "#".
Uri civicLinkAddress(Uri url) {
  final strategy = ui_web.urlStrategy;
  final inPage = url.path.isEmpty && !url.hasQuery && url.hasFragment;
  if (url.hasScheme || inPage || strategy == null) return url;
  return Uri.parse(strategy.prepareExternalUrl(url.toString()));
}
