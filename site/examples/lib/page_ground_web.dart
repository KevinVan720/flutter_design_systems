import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'page_ground.dart';

/// [app], and where it fills the browser's page that page in the app's own
/// colour. It shows round the app where the browser draws its bars over the page,
/// and for a moment as its keyboard comes or the page is pulled.
Widget onPage(Widget app) {
  final body = web.document.body;
  if (body?.getAttribute('flt-embedding') != 'full-page' ||
      web.window.parent != web.window) {
    return app;
  }
  return PageGround(onGround: _show, child: app);
}

void _show(Color ground) {
  final page = web.document.documentElement! as web.HTMLElement;
  final css =
      '#${(ground.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
  final dark = ground.computeLuminance() < .18;
  page.style
    ..setProperty('color-scheme', dark ? 'dark' : 'light')
    ..backgroundColor = css;
  web.document.body!.style.backgroundColor = css;
  // The colour of a phone's bars in Chrome. Flutter's own is the app's accent.
  (web.document.querySelector('meta[name=theme-color]')! as web.HTMLMetaElement)
          .content =
      css;
}
