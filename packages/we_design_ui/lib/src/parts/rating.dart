import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Stars to give or to show: a press, a drag across them or a number key sets
/// them.
///
/// ```dart
/// WeRating(
///   value: stars,
///   semanticLabel: 'Your rating',
///   onChanged: (next) => setState(() => stars = next),
/// )
/// ```
///
/// {@category Inputs}
class WeRating extends StatelessWidget {
  /// [value] of [count] stars.
  const WeRating({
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

  /// Its look over [WeThemeData.ratingStyle]: the stars' colour as
  /// [WeStyle.iconColor], and the ground under them.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).ratingStyle];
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
        WePart(context, layers, {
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

  Widget _star(WePart part, RawRatingItemDetails star) {
    final c = part.colors;
    final ink = part.iconInk(c.yellow);
    final full = CustomPaint(
      size: Size.square(size),
      painter: _StarPainter(
        fill: star.fill,
        // Under a pointer, the stars it would add.
        color: star.isPreview && star.index >= value
            ? ink.withValues(alpha: ink.a / 2)
            : ink,
        empty: c.line,
        mirrored: part.direction == TextDirection.rtl,
      ),
    );
    if (readOnly) {
      return Padding(padding: const EdgeInsets.all(2), child: full);
    }
    return part.surface(
      WeFace(radius: part.corners.tag, focusGap: -2),
      rim: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: full,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: 5))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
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

  @override
  void paint(Canvas canvas, Size size) {
    final star = weIconPath(WeIcons.starFilled);
    canvas
      ..save()
      ..scale(size.width / 24);
    if (fill < 1) canvas.drawPath(star, Paint()..color = empty);
    if (fill > 0) {
      final box = star.getBounds();
      final wide = box.width * fill;
      canvas
        ..clipRect(
          Rect.fromLTWH(
            mirrored ? box.right - wide : box.left,
            box.top,
            wide,
            box.height,
          ),
        )
        ..drawPath(star, Paint()..color = color);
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
