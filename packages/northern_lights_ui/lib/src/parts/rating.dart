import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Stars for giving or showing a rating.
///
/// ```dart
/// AuroraRating(
///   value: stars,
///   semanticLabel: 'Your rating',
///   onChanged: (next) => setState(() => stars = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraRating extends StatelessWidget {
  /// A rating of [value] out of [count] stars.
  const AuroraRating({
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

  /// How many stars are filled. A fraction fills some of a star, as for an
  /// average.
  final double value;

  /// Called with the new rating; null disables it.
  final ValueChanged<double>? onChanged;

  /// How many stars there are.
  final int count;

  /// Whether half a star can be chosen.
  final bool allowHalf;

  /// Whether it only shows the [value].
  final bool readOnly;

  /// The width of a star.
  final double size;

  /// The name for a screen reader; null is "Rating" in the app's language.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AuroraThemeData.ratingStyle]: the light and the
  /// background of the star that is pressed, and the colour of the stars
  /// ([AuroraStyle.iconColor]).
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).ratingStyle];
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
        AuroraPart(context, layers, {
          // The line of focus stands round the last star given.
          for (final state in star.states)
            if (state != WidgetState.focused || star.index == _last) state,
          if (off) WidgetState.disabled,
        }),
        star,
      ),
    );
  }

  int get _last => (value - 0.001).floor().clamp(0, count - 1);

  Widget _star(AuroraPart part, RawRatingItemDetails star) {
    final c = part.colors;
    // The star that a press here would give.
    final here = part.isPressed || part.isFocused;
    final ink = part.iconInk(c.ink);
    final full = CustomPaint(
      size: Size.square(size),
      painter: _StarPainter(
        fill: star.fill,
        // Under a pointer, the stars it would add.
        color: star.isPreview && star.index >= value
            ? ink.withValues(alpha: ink.a * 0.62)
            : ink,
        outline: part.isDisabled ? c.inkOff : c.inkFaint,
        mirrored: part.direction == TextDirection.rtl,
      ),
    );
    final box = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: part.isTouch ? 6 : 4,
        vertical: part.isTouch ? 10 : 5,
      ),
      child: full,
    );
    if (readOnly) {
      return Padding(padding: const EdgeInsets.all(1.5), child: full);
    }
    return part.surface(
      AuroraFace(
        fill: c.raised,
        radius: 11,
        opacity: here ? 1 : 0,
        flare: here && !part.isPlain
            ? const AuroraFlare(width: 1, height: 18)
            : null,
      ),
      rim: false,
      child: box,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.fill,
    required this.color,
    required this.outline,
    required this.mirrored,
  });

  final double fill;
  final Color color, outline;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24);
    final star = auroraIconPath(AuroraIcons.star);
    if (fill < 1) {
      canvas.drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeJoin = StrokeJoin.round
          ..color = outline,
      );
    }
    if (fill > 0) {
      final box = star.getBounds().inflate(1);
      final wide = box.width * fill;
      if (fill < 1) {
        canvas.clipRect(
          Rect.fromLTWH(
            mirrored ? box.right - wide : box.left,
            box.top,
            wide,
            box.height,
          ),
        );
      }
      canvas
        ..drawPath(star, Paint()..color = color)
        ..drawPath(
          star,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..strokeJoin = StrokeJoin.round
            ..color = color,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.color != color ||
      old.outline != outline ||
      old.mirrored != mirrored;
}
