import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A rating with stars, to choose or only to show.
///
/// A press, a drag or a number key sets it.
///
/// ```dart
/// AntRate(
///   value: stars,
///   semanticLabel: 'Your rating',
///   onChanged: (next) => setState(() => stars = next),
/// )
/// ```
///
/// {@category Inputs}
class AntRate extends StatelessWidget {
  /// A rating of [value] stars.
  const AntRate({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.size = AntSize.middle,
    this.icon,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(value >= 0 && value <= count, 'value is between 0 and count');

  /// The number of filled stars. A part of a star is shown too, such as for an
  /// average.
  final double value;

  /// Called with the new number of stars; when null, it only shows the [value].
  final ValueChanged<double>? onChanged;

  /// The number of stars.
  final int count;

  /// Whether half stars can be chosen.
  final bool allowHalf;

  /// The size of a star on a desktop.
  final AntSize size;

  /// The icon, instead of a star, such as a heart.
  final AntIconData? icon;

  /// The name for a screen reader; "Rating" in the app's language when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AntThemeData.rateStyle].
  ///
  /// Uses only `iconColor`, the colour of the filled stars, `backgroundColor`,
  /// that of the empty ones, `iconSize`, the border, `borderRadius` and
  /// `shadows`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).rateStyle];
    final rest = AntPart(context, layers, const {});
    final gap = rest.isMobile ? 0.0 : rest.metrics.xs;
    return RawRating(
      value: value,
      onChanged: onChanged,
      itemCount: count,
      allowHalf: allowHalf,
      readOnly: onChanged == null,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      layoutBuilder: (context, stars) =>
          Row(mainAxisSize: MainAxisSize.min, spacing: gap, children: stars),
      itemBuilder: (context, star) => _star(
        AntPart(context, layers, {
          // The ring of focus stands round the last star given.
          for (final state in star.states)
            if (state != WidgetState.focused || star.index == _last) state,
        }),
        star,
      ),
    );
  }

  int get _last => (value - 0.001).floor().clamp(0, count - 1);

  Widget _star(AntPart part, RawRatingItemDetails star) {
    final c = part.colors;
    final phone = part.isMobile;
    final side =
        part.look.iconSize ??
        (phone
            ? 25.2
            : switch (size) {
                AntSize.small => part.metrics.controlHeightLarge * 0.375,
                AntSize.middle => part.metrics.controlHeightLarge * 0.5,
                AntSize.large => part.metrics.controlHeightLarge * 0.625,
              });
    final gold =
        part.look.iconColor ??
        (phone
            ? (c.isDark ? const Color(0xFFFFA930) : const Color(0xFFFF9F18))
            : c.hue(AntHue.yellow)[6]);
    final empty =
        part.look.backgroundColor ?? (phone ? c.border : c.fillSecondary);
    final shape = _Star(
      icon: icon ?? (phone ? AntMarks.star : AntIcons.starFilled),
      size: side,
      fill: star.fill,
      color: gold,
      empty: empty,
    );
    return part.surface(
      AntFace(radius: part.corners.sm, focusGap: 0),
      child: Padding(
        padding: EdgeInsets.all(phone ? 3 : 0),
        child: phone || onChanged == null
            ? shape
            : _Growing(focused: part.isFocused, child: shape),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: 5))
      ..add(FlagProperty('allowHalf', value: allowHalf, ifTrue: 'halves'))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The star under the pointer is a little larger.
class _Growing extends StatefulWidget {
  const _Growing({required this.focused, required this.child});

  final bool focused;
  final Widget child;

  @override
  State<_Growing> createState() => _GrowingState();
}

class _GrowingState extends State<_Growing> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: AnimatedScale(
      duration: rawReduceMotionOf(context) ? Duration.zero : antMid,
      scale: _over || widget.focused ? 1.1 : 1,
      child: widget.child,
    ),
  );
}

class _Star extends StatelessWidget {
  const _Star({
    required this.icon,
    required this.size,
    required this.fill,
    required this.color,
    required this.empty,
  });

  final AntIconData icon;
  final double size, fill;
  final Color color, empty;

  @override
  Widget build(BuildContext context) {
    AntIcon star(Color color) =>
        AntIcon(icon, size: size, color: color, applyTextScaling: false);
    if (fill >= 1) return star(color);
    return Stack(
      children: [
        star(empty),
        if (fill > 0)
          ClipRect(
            clipper: _Share(fill, Directionality.of(context)),
            child: star(color),
          ),
      ],
    );
  }
}

class _Share extends CustomClipper<Rect> {
  const _Share(this.share, this.direction);

  final double share;
  final TextDirection direction;

  @override
  Rect getClip(Size size) => direction == TextDirection.ltr
      ? Rect.fromLTWH(0, 0, size.width * share, size.height)
      : Rect.fromLTRB(size.width * (1 - share), 0, size.width, size.height);

  @override
  bool shouldReclip(_Share old) =>
      old.share != share || old.direction != direction;
}
