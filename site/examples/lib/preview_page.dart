import 'package:flutter/widgets.dart';
import 'package:stint_core/stint_core.dart' show LookAdjustments;

import 'preview_look.dart';
import 'preview_platform.dart';

/// The [example] of [component] in the app of [look], as a component's page of
/// the documentation shows it.
class PreviewPage extends StatelessWidget {
  const PreviewPage({
    required this.look,
    required this.component,
    required this.example,
    required this.navigator,
    this.brightness = Brightness.light,
    this.preset,
    this.palette,
    this.scale = 1,
    this.direction = TextDirection.ltr,
    this.alignment = Alignment.center,
    this.identifier,
    super.key,
  });

  final PreviewLook look;
  final String component;
  final WidgetBuilder example;
  final GlobalKey<NavigatorState> navigator;
  final Brightness brightness;
  final String? preset, palette;
  final double scale;
  final TextDirection direction;
  final Alignment alignment;

  /// What the checks in a browser find the example by.
  final String? identifier;

  @override
  Widget build(BuildContext context) => look.wrapTheme(
    brightness,
    preset,
    palette,
    navigator,
    (context, navigator) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          textScaler: TextScaler.linear(scale),
          platformBrightness: brightness,
        ),
        child: Directionality(
          textDirection: direction,
          child: PreviewScrolling(child: navigator!),
        ),
      );
    },
    Padding(
      padding: EdgeInsets.symmetric(
        vertical: 20,
        horizontal:
            look.toEdges.contains(component) &&
                MediaQuery.sizeOf(context).width < 640
            ? 0
            : 20,
      ),
      child: Align(
        alignment: alignment,
        child: Semantics(
          container: true,
          // The specimen's nodes stay its own: a text field's node keeps the
          // field's bounds instead of taking the whole specimen's, so a click
          // beside the field is a tap outside it, as in an app.
          explicitChildNodes: true,
          identifier: identifier,
          child: Builder(builder: example),
        ),
      ),
    ),
  );
}

/// A preview on [platform], with what the page round it has changed.
Widget previewOn(
  TargetPlatform platform, {
  required Map<String, String> adjusted,
  required Widget child,
}) => PreviewPlatform(
  platform: platform,
  child: LookAdjustments(values: adjusted, child: child),
);
