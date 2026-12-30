import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../theme.dart';
import 'cap_label.dart';
import 'slots.dart';
import 'controls.dart';
import 'styled.dart';
import 'trailing_glyph.dart';

/// The header of a sheet: its title, its buttons and its close button.
class MinimalSheetHeader extends StatelessWidget {
  /// A header titled [title].
  const MinimalSheetHeader({
    super.key,
    this.title,
    this.scope,
    this.actions = const <Widget>[],
    this.close,
  });

  /// The title.
  final Widget? title;

  /// A text before the title, such as the name of a project.
  final Widget? scope;

  /// Buttons at the end, before [close].
  final List<Widget> actions;

  /// The close button; null for none.
  final Widget? close;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final scope = this.scope;
    final close = this.close;
    // The close is a bare cross in a bar square: its ink, not its square,
    // ends on the body's keyline, the square hanging past it.
    final square = t.density.height(MinimalChromeMetrics.barControl);
    final hang =
        (square - MinimalIconSize.i18) / 2 +
        MinimalIconSize.i18 * minimalCrossBearing;
    // The band is as tall as the close's whole target: the tap floor in
    // force, never less than its square with 4 px of air each side. It
    // grows with the title's line at the reader's text size.
    return SizedBox(
      height: RawControlBox.grownHeight(
        context,
        math.max(minimalTapTargetHeight(context), square + MinimalSpacing.s8),
        scope == null ? t.h3 : t.bodySmall,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: MinimalChromeMetrics.sheetPad,
          end: close == null
              ? MinimalChromeMetrics.sheetPad
              : math.max(0, MinimalChromeMetrics.sheetPad - hang),
        ),
        // A long scope (a team, a project name) ellipsizes inside at most
        // [_scopeShare] of the band, so the title always keeps a line.
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              if (scope != null) ...[
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * _scopeShare,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: MinimalChromeMetrics.sheetPillPad,
                      vertical: MinimalSpacing.s2,
                    ),
                    decoration: minimalFrame(
                      t.shapes.mark,
                      fill: t.muted,
                      side: minimalLineSide(t.border, t.hairline),
                    ),
                    child: minimalCapLabel(
                      minimalText(
                        scope,
                        style: t.bodySmall.medium.c(t.foreground),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
              ],
              Expanded(
                child: minimalCapLabel(
                  minimalText(
                    title ?? const Text(''),
                    style: scope == null
                        ? t.h3
                        : t.bodySmall.c(t.mutedForeground),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              for (final action in actions) ...[
                const SizedBox.square(dimension: MinimalSpacing.s4),
                action,
              ],
              if (close != null) ...[
                const SizedBox.square(dimension: MinimalSpacing.s4),
                close,
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// The most of the width that [scope] can take.
  static const double _scopeShare = 0.5;
}
