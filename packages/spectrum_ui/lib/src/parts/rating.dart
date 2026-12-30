import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A rating with stars, to choose or only to show.
///
/// A press, a drag or a number key sets it.
///
/// ```dart
/// SpectrumRating(
///   value: stars,
///   semanticLabel: 'Your rating',
///   onChanged: (next) => setState(() => stars = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumRating extends StatelessWidget {
  /// A rating with [count] stars.
  const SpectrumRating({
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

  /// The number of filled stars. A part of a star is shown too, such as for an
  /// average.
  final double value;

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The number of stars.
  final int count;

  /// Whether half stars can be chosen.
  final bool allowHalf;

  /// Whether it only shows [value].
  final bool readOnly;

  /// The width of a star.
  final double size;

  /// The name for a screen reader; "Rating" in the app's language when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [SpectrumThemeData.ratingStyle]. `iconColor` is the colour
  /// of the stars.
  ///
  /// Doesn't use `textStyle`, `iconSize`, `padding`, `minimumSize` and
  /// `mouseCursor`. A [readOnly] rating uses only `iconColor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).ratingStyle];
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
        SpectrumPart(context, layers, {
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

  Widget _star(SpectrumPart part, RawRatingItemDetails star) {
    final c = part.colors;
    // The star that a press here would give.
    final here = part.isPressed || part.isFocused;
    final ink = part.iconInk(part.isDisabled ? c.disabled : c.accent[900]);
    final full = CustomPaint(
      size: Size.square(size),
      painter: _StarPainter(
        fill: star.fill,
        // Under a pointer, the stars it would add.
        color: star.isPreview && star.index >= value
            ? ink.withValues(alpha: ink.a * 0.62)
            : ink,
        outline: part.isDisabled ? c.gray[300] : c.detail,
        mirrored: part.direction == TextDirection.rtl,
      ),
    );
    final box = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: part.isMedium ? 4 : 6,
        vertical: part.isMedium ? 5 : 10,
      ),
      child: full,
    );
    if (readOnly) {
      return Padding(padding: const EdgeInsets.all(1.5), child: full);
    }
    return part.surface(
      SpectrumFace(
        fill: c.gray[100].withValues(alpha: here ? null : 0),
        radius: part.corners.control,
        // Close round it: the stars stand close.
        focusGap: 0,
      ),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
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

  static final Path _line = spectrumIconPath(SpectrumIcons.star.path);
  static final Path _star = spectrumIconPath(SpectrumIcons.starFilled.path);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 20, size.height / 20);
    if (fill < 1) canvas.drawPath(_line, Paint()..color = outline);
    if (fill > 0) {
      final box = _star.getBounds();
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
      canvas.drawPath(_star, Paint()..color = color);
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
