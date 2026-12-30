import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';

import 'link_address.dart';

/// Makes something a link to [url], for a screen reader and the browser too.
///
/// A press calls [onPressed], or opens [url] when that is null. On the web,
/// Ctrl or Cmd opens a new tab.
class CivicLinkTarget extends StatelessWidget {
  /// A link to [url].
  const CivicLinkTarget({
    super.key,
    required this.url,
    required this.onPressed,
    required this.builder,
  });

  /// The web address or the route of the app.
  final Uri url;

  /// Called when pressed; when null, a press opens [url].
  final VoidCallback? onPressed;

  /// Builds the content; call the given function when it is pressed.
  final Widget Function(BuildContext context, VoidCallback? press) builder;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      link: true,
      linkUrl: civicLinkAddress(url),
      child: Link(
        uri: url,
        builder: (context, follow) => builder(context, _press(follow)),
      ),
    ),
  );

  VoidCallback? _press(FollowLink? follow) {
    final go = onPressed;
    if (follow == null) return go;
    return () {
      if (kIsWeb && _newTabHeld()) {
        unawaited(
          launchUrl(
            Uri.base.resolveUri(civicLinkAddress(url)),
            webOnlyWindowName: '_blank',
          ),
        );
      } else if (go != null) {
        go();
      } else {
        unawaited(follow());
      }
    };
  }

  /// Whether the key for a new tab is held: Cmd on Apple's platforms, else
  /// Ctrl.
  static bool _newTabHeld() {
    final keys = HardwareKeyboard.instance;
    return switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS => keys.isMetaPressed,
      _ => keys.isControlPressed,
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Uri>('url', url))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}
