import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../fonts.dart';
import '../surface.dart';
import '../theme.dart';
import 'content.dart';
import 'corners.dart';
import 'menu_parts.dart';

/// A row of a list a field opens, a select's, a combobox's or a tag input's: its
/// words on the row's plate, the value's in jade, semibold, with a tick at its
/// end. The plate is lit under the pointer and where the keys are, as a menu's
/// row is: the plate alone, no streak of light across the row.
class GlossOptionRow extends StatelessWidget {
  /// A row saying [label] in [states].
  const GlossOptionRow({
    super.key,
    required this.label,
    required this.states,
    this.leading,
    this.minHeight,
  });

  /// Its words.
  final Widget label;

  /// Its states: selected is the value.
  final Set<WidgetState> states;

  /// A glyph before the words.
  final Widget? leading;

  /// The least height it takes; null: 4 less than a control's.
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final chosen = states.contains(WidgetState.selected);
    final disabled = states.contains(WidgetState.disabled);
    final weight = chosen ? FontWeight.w600 : FontWeight.w400;
    final plate = glossRowPlate(
      c,
      highlighted:
          !disabled &&
          (states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered)),
      pressed: states.contains(WidgetState.pressed),
      radius: glossCorner(theme, RawCorner.medium) - glossPanelInset,
    );
    final ink = disabled
        ? c.textDisabled
        : chosen
        ? glossJadeOn(c, plate)
        : c.text;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: minHeight ?? theme.controlHeight - 4,
      ),
      child: AnimatedGlossSurface(
        decoration: plate.copyWith(foreground: ink),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: GlossSpacing.medium,
            vertical: GlossSpacing.tight,
          ),
          child: Row(
            children: [
              if (leading case final leading?)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: GlossSpacing.small,
                  ),
                  child: leading,
                ),
              Expanded(
                child: RawCapCenter(
                  capHeightFactor: glossCapHeightFactor,
                  child: glossContent(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.body.copyWith(
                      color: ink,
                      fontWeight: weight,
                      fontVariations: glossWeightAxis(weight),
                    ),
                  ),
                ),
              ),
              if (chosen)
                CustomPaint(
                  size: Size.square(MediaQuery.textScalerOf(context).scale(16)),
                  painter: _Tick(ink),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tick extends CustomPainter {
  _Tick(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.16, size.height * 0.54)
        ..lineTo(size.width * 0.42, size.height * 0.78)
        ..lineTo(size.width * 0.86, size.height * 0.26),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_Tick old) => old.color != color;
}
