/// The panel of an empty list, and of one that couldn't be loaded.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../lists.dart';
import '../material.dart';
import '../theme.dart';
import 'slot.dart';
import 'window.dart';

/// A panel with a small display, a title, a text and a button.
class ApplianceStatePlate extends StatelessWidget {
  /// A panel with [title].
  const ApplianceStatePlate({
    super.key,
    required this.reading,
    required this.title,
    this.message,
    this.action,
    this.lit = false,
    this.lamp,
    this.style,
  });

  /// What the display shows.
  final String reading;

  /// Whether the display is at full strength, as for the code of an error, and
  /// not faint.
  final bool lit;

  /// The colour of a light beside the title; null shows none.
  final Color? lamp;

  /// The title: a [Text] or any widget.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// The button below.
  final Widget? action;

  /// Its style, over [ApplianceThemeData.displayStyle]; `foregroundColor` and
  /// `textStyle` are for the title.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).displayStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final heading = applianceSlot(
      title,
      look.text(t.heading).copyWith(color: look.foregroundColor ?? c.text),
      (words, style) => Text(words, textAlign: TextAlign.center, style: style),
    );
    return AppliancePanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: ConstrainedBox(
              constraints: look.boxOf(
                const BoxConstraints(minWidth: 120, minHeight: 56),
              ),
              child: ApplianceSurface(
                // The style's face is the display window's.
                decoration: applianceWindowDecoration(
                  theme,
                  look.on(
                    ApplianceSurfaceDecoration.well(
                      c,
                      fill: look.backgroundColor ?? c.display,
                      radius: theme.radiusWell,
                    ),
                  ),
                ),
                child: applianceWindowFigures(
                  theme,
                  Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        reading,
                        style: t.display.copyWith(
                          color: lit
                              ? c.onDisplay
                              : c.onDisplay.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: ApplianceSpacing.regular),
          Semantics(
            header: true,
            child: lamp == null
                ? heading
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ApplianceLamp(lit: true, color: lamp),
                      const SizedBox(width: ApplianceSpacing.small),
                      Flexible(child: heading),
                    ],
                  ),
          ),
          if (message case final message?) ...[
            const SizedBox(height: ApplianceSpacing.small),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ApplianceMetrics.readingWidth,
              ),
              child: applianceSlot(
                message,
                t.body.copyWith(color: c.textMuted),
                (words, style) =>
                    Text(words, textAlign: TextAlign.center, style: style),
              ),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: ApplianceSpacing.large),
            action!,
          ],
        ],
      ),
    );
  }
}
