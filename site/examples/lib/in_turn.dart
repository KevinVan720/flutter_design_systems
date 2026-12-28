import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// How long one preview's look keeps the next preview waiting at most.
const _longest = Duration(seconds: 10);

/// How much later a preview out of sight asks, so that one in sight is first.
const _outOfSight = Duration(milliseconds: 300);

/// Loads a look once the previews that asked before on the same page have
/// theirs, or couldn't get it, or have kept the others waiting for [_longest].
///
/// Every preview is an app in a frame of its own, and a look comes in some 500
/// pieces of code. Three previews that ask at once have more requests open than
/// Chrome allows a page: from a slow server it refused the rest, and a preview
/// stayed empty. In turn, the first loads the pieces and the others find them in
/// the browser's store.
Future<T> inTurn<T extends Object>(Future<T> Function() load) async {
  final navigator = web.window.navigator;
  // Not in an older browser, nor on a page that isn't served over https.
  if (!navigator.has('locks')) return load();
  if (!_inSight) await Future<void>.delayed(_outOfSight);
  final loaded = Completer<T>();
  JSPromise<JSAny?> held(web.Lock? _) {
    final loading = load();
    loaded.complete(loading);
    return loading
        .then<JSAny?>((_) => null, onError: (_) => null)
        .timeout(_longest, onTimeout: () => null)
        .toJS;
  }

  navigator.locks.request('looks of $_page', held.toJS).toDart.ignore();
  return loaded.future;
}

/// Whether the reader sees the preview's frame, or some of it. A preview that
/// is the whole page, or on a page of another site, counts as seen.
bool get _inSight {
  final frame = web.window.frameElement;
  if (frame == null) return true;
  final place = frame.getBoundingClientRect();
  return place.bottom > 0 && place.top < web.window.parent!.innerHeight;
}

/// The page the preview is on, so that another tab doesn't wait for it: when it
/// was opened, to a fraction of a millisecond.
double get _page {
  try {
    return (web.window.parent ?? web.window).performance.timeOrigin;
  } catch (_) {
    // A page of another site doesn't say.
    return web.window.performance.timeOrigin;
  }
}
