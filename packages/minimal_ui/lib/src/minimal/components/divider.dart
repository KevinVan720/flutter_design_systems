/// A line between two things.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../theme.dart';

/// A line between two things, with an optional [label] in it, such as "or".
/// Between rows it isn't needed: they have lines of their own.
///
/// ```dart
/// MinimalDivider(label: Text('or'))
/// ```
class MinimalDivider extends StatelessWidget {
  /// A line from side to side.
  const MinimalDivider({
    super.key,
    this.label,
    this.indent = 0,
    this.endIndent = 0,
    this.space,
    this.style,
  }) : vertical = false;

  /// A line from top to bottom, for a row of controls. The row needs a height.
  const MinimalDivider.vertical({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.space,
    this.style,
  }) : vertical = true,
       label = null;

  /// The text in the middle of the line.
  final Widget? label;

  /// The space before the line, or above a vertical one.
  final double indent;

  /// The space after the line, or below a vertical one.
  final double endIndent;

  /// Its height with the space around the line, or its width when it is
  /// vertical; null uses the style's size, or 16.
  final double? space;

  /// Its style, over [MinimalComponentThemes.divider]. `side` is the line;
  /// `foregroundColor` and `textStyle` are the label's.
  ///
  /// Uses only `foregroundColor`, `sideColor`, `side`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final MinimalStyle? style;

  /// Whether it runs from top to bottom.
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.divider], const {});
    final line0 = so.side;
    final ink = line0?.color ?? so.sideColor ?? t.border;
    final thick = line0?.width ?? t.hairline;
    final rule = ColoredBox(color: ink);
    final room = so.paddingIn(context) ?? EdgeInsets.zero;
    final across = so.boxSize(Size.square(space ?? MinimalSpacing.s16));
    if (vertical) {
      return Semantics(
        // A rule says nothing to a screen reader.
        excludeSemantics: true,
        child: SizedBox(
          width: across.width,
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(
                top: indent + room.top,
                bottom: endIndent + room.bottom,
              ),
              // The height it stands in; none where that is unbounded.
              child: LimitedBox(
                maxHeight: 0,
                child: SizedBox(
                  width: thick,
                  height: double.infinity,
                  child: rule,
                ),
              ),
            ),
          ),
        ),
      );
    }
    final words = label;
    final line = SizedBox(height: thick, child: rule);
    final ends = EdgeInsetsDirectional.only(start: indent, end: endIndent)
        .resolve(Directionality.of(context))
        .add(EdgeInsets.only(left: room.left, right: room.right));
    if (words == null) {
      return ExcludeSemantics(
        child: SizedBox(
          height: across.height,
          child: Padding(
            padding: ends,
            child: Row(children: [Expanded(child: line)]),
          ),
        ),
      );
    }
    // The words keep a 24 px stretch of rule on each side; past that (large
    // text, a narrow column) they wrap, and the divider grows to hold them.
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: across.height),
        child: Padding(
          padding: ends,
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(child: line),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: math.max(
                      0,
                      box.maxWidth - 2 * MinimalSpacing.s24,
                    ),
                  ),
                  child: Padding(
                    padding: MinimalInsets.horizontal12,
                    child: minimalText(
                      words,
                      textAlign: TextAlign.center,
                      style: so.text(
                        t.caption,
                        so.foregroundColor ?? t.textTertiary,
                      ),
                    ),
                  ),
                ),
                Expanded(child: line),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DoubleProperty('indent', indent, defaultValue: 0))
      ..add(DoubleProperty('endIndent', endIndent, defaultValue: 0))
      ..add(DoubleProperty('space', space, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('vertical', vertical))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
