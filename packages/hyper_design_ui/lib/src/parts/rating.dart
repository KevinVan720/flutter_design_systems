import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../face/surface.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Stars to give or to show: a press, a drag across them or a number key sets
/// them.
///
/// ```dart
/// HyperRating(
///   value: stars,
///   semanticLabel: 'Your rating',
///   onChanged: (next) => setState(() => stars = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperRating extends StatelessWidget {
  /// [value] of [count] stars.
  const HyperRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 24,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(value >= 0 && value <= count, 'value is between 0 and count');

  /// How many stars are filled; a part of one shows too, as in an average.
  final double value;

  /// Called with the new number; null turns it off.
  final ValueChanged<double>? onChanged;

  /// How many stars there are.
  final int count;

  /// Whether half a star can be given.
  final bool allowHalf;

  /// Whether it only shows [value], as an average does.
  final bool readOnly;

  /// How wide a star is.
  final double size;

  /// Its name for a screen reader; "Rating" in the reader's language when
  /// null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [HyperThemeData.ratingStyle]: the feel and the
  /// stars' colour as
  /// [HyperStyle.iconColor].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).ratingStyle];
    final off = onChanged == null && !readOnly;
    return RawRating(
      value: value,
      onChanged: onChanged,
      itemCount: count,
      allowHalf: allowHalf,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      layoutBuilder: (context, stars) =>
          Row(mainAxisSize: MainAxisSize.min, children: stars),
      itemBuilder: (context, star) => _star(
        HyperPart(context, layers, {
          ...star.states,
          if (off) WidgetState.disabled,
        }),
        star,
      ),
    );
  }

  Widget _star(HyperPart part, RawRatingItemDetails star) {
    final c = part.colors;
    // The star that the keyboard is at.
    final here =
        part.isFocused &&
        star.index == (value - 0.001).floor().clamp(0, count - 1);
    final ink = part.isDisabled
        ? c.fade(part.accent)
        : part.look.iconColor ?? part.accent;
    final full = CustomPaint(
      size: Size.square(size),
      painter: _StarPainter(
        fill: star.fill,
        color: star.isPreview ? ink.withValues(alpha: ink.a * 0.62) : ink,
        empty: c.off,
        mirrored: part.direction == TextDirection.rtl,
      ),
    );
    if (readOnly) {
      return Padding(padding: const EdgeInsets.all(1.5), child: full);
    }
    return Builder(
      builder: (context) {
        final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
        return HyperSurface(
          states: part.states,
          feel: part.feel,
          washes: false,
          face: HyperFace(
            fill: c.card.withValues(alpha: 0),
            radius: 12,
            line: here ? 1 : 0,
            lineGap: -2.5,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: touch ? 6 : 4,
              vertical: touch ? 10 : 5,
            ),
            child: HyperSprung(
              value: part.isPressed ? 1.14 : 1,
              motion: HyperMotion.grow,
              builder: (context, size, child) =>
                  Transform.scale(scale: size, child: child),
              child: full,
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: 5))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.fill,
    required this.color,
    required this.empty,
    required this.mirrored,
  });

  final double fill;
  final Color color, empty;
  final bool mirrored;

  // The square the star is drawn in.
  static final double _box = HyperIcons.star.box.width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _box, size.height / _box);
    final star = hyperIconPath(HyperIcons.star);
    // The line round it makes its points round.
    void draw(Color color) => canvas
      ..drawPath(star, Paint()..color = color)
      ..drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _box / 15
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    if (fill < 1) draw(empty);
    if (fill > 0) {
      if (fill < 1) {
        final box = star.getBounds().inflate(_box / 24);
        final wide = box.width * fill;
        canvas.clipRect(
          Rect.fromLTWH(
            mirrored ? box.right - wide : box.left,
            box.top,
            wide,
            box.height,
          ),
        );
      }
      draw(color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.color != color ||
      old.empty != empty ||
      old.mirrored != mirrored;
}
