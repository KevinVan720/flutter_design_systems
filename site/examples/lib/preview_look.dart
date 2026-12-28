import 'package:flutter/widgets.dart';

/// The route table and application theme of one deferred example library.
class PreviewLook {
  const PreviewLook(
    this.name,
    this.wrapTheme,
    this.examples, {
    this.toEdges = const {},
    this.android = false,
  });

  final String name;
  final Widget Function(
    Brightness,
    String?,
    String?,
    GlobalKey<NavigatorState>,
    TransitionBuilder,
    Widget,
  )
  wrapTheme;
  final Map<String, WidgetBuilder> examples;

  /// The components that reach the sides of a phone's window: the look's
  /// "toEdges" in looks.json.
  final Set<String> toEdges;

  /// Whether the look comes from Android, so that its phone is an Android one:
  /// "phone": "android" in looks.json. Any other look's is an iPhone.
  final bool android;
}
