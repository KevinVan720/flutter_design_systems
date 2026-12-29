import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'spin.dart';
import 'status.dart';

/// How many things wait: a red figure, or a red dot, on the corner of [child]
/// or alone.
///
/// ```dart
/// AntBadge(
///   count: unread,
///   semanticLabel: '$unread unread',
///   child: const AntIcon(AntIcons.bellOutlined),
/// )
/// ```
///
/// {@category Data}
class AntBadge extends StatelessWidget {
  /// The figure [count].
  const AntBadge({
    super.key,
    required int this.count,
    this.overflowCount = 99,
    this.showZero = false,
    this.size = AntSize.middle,
    this.hue,
    this.semanticLabel,
    this.style,
    this.child,
  }) : dot = false,
       status = null,
       label = null;

  /// A dot, while [shows].
  const AntBadge.dot({
    super.key,
    bool shows = true,
    this.hue,
    this.semanticLabel,
    this.style,
    this.child,
  }) : count = shows ? 1 : 0,
       overflowCount = 99,
       showZero = false,
       size = AntSize.middle,
       dot = true,
       status = null,
       label = null;

  /// A dot in the colour of [status] with its [label] beside it.
  const AntBadge.status({
    super.key,
    required AntStatus this.status,
    this.hue,
    this.label,
    this.semanticLabel,
    this.style,
  }) : count = null,
       overflowCount = 99,
       showZero = false,
       size = AntSize.middle,
       dot = false,
       child = null;

  /// How many.
  final int? count;

  /// The most it says; more is this with a plus.
  final int overflowCount;

  /// Whether it shows a 0.
  final bool showZero;

  /// How large the figure is: 14 high when small, else 20.
  final AntSize size;

  /// Its colour in place of red, or of what [status] says.
  final AntHue? hue;

  /// Whether it is a dot.
  final bool dot;

  /// How something stands, for a dot with words.
  final AntStatus? status;

  /// The words beside that dot.
  final Widget? label;

  /// What a screen reader says for the figure or the dot.
  final String? semanticLabel;

  /// Its look over [AntThemeData.badgeStyle]: the ground and the figure.
  final AntStyle? style;

  /// What it stands on.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).badgeStyle,
    ], const {});
    if (status case final own?) return _status(part, own);
    final shows = count! > 0 || showZero;
    final own = child;
    final Widget sign = Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: dot ? _dot(part) : _figure(part),
    );
    if (own == null) return shows ? sign : const SizedBox.shrink();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        own,
        PositionedDirectional(
          top: 0,
          end: 0,
          child: FractionalTranslation(
            translation: Offset(
              part.direction == TextDirection.ltr ? 0.5 : -0.5,
              -0.5,
            ),
            child: _Popping(shows: shows, child: sign),
          ),
        ),
      ],
    );
  }

  Color _fill(AntPart part) =>
      part.look.backgroundColor ??
      (hue == null ? part.colors.error.base : part.colors.hue(hue!)[6]);

  Widget _dot(AntPart part) => AntSurface(
    face: AntFace(
      fill: _fill(part),
      radius: double.infinity,
      shadows: [
        if (!part.isMobile && child != null)
          BoxShadow(color: part.colors.container, spreadRadius: 1),
      ],
    ),
    child: SizedBox.square(
      dimension: part.isMobile ? 10 : part.type.small.fontSize! / 2,
    ),
  );

  Widget _figure(AntPart part) {
    final phone = part.isMobile;
    final small = part.type.small;
    final l = RawWidgetsLocalizations.of(part.context);
    final words = count! > overflowCount
        ? '${l.formatDecimal(overflowCount)}+'
        : l.formatDecimal(count!);
    final high = phone
        ? 14.0
        : size == AntSize.small
        ? part.type.base.fontSize!
        : (small.fontSize! * small.height!).roundToDouble();
    final line = MediaQuery.textScalerOf(part.context).scale(high);
    return AntSurface(
      face: AntFace(
        fill: _fill(part),
        radius: double.infinity,
        shadows: [
          if (!phone) BoxShadow(color: part.colors.container, spreadRadius: 1),
        ],
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: phone ? 8 : line,
          minHeight: line,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: phone
                ? 4
                : words.length > 1
                ? (size == AntSize.small ? 4 : part.metrics.xs)
                : 0,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              words,
              maxLines: 1,
              style: part.text(
                small.copyWith(
                  fontSize: phone ? small.fontSize! * 9 / 13 : small.fontSize,
                  height: phone ? 12 / 9 : high / small.fontSize!,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                part.ink(part.colors.onSolid),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _status(AntPart part, AntStatus own) {
    final c = part.colors;
    final fill = hue == null
        ? antStatusTone(c, own)?.base ?? c.textQuaternary
        : c.hue(hue!)[6];
    final words = label;
    final dot = Semantics(
      label: semanticLabel,
      child: _StatusDot(
        color: part.look.backgroundColor ?? fill,
        size: part.isMobile ? 6 : part.type.small.fontSize! / 2,
        lives: own == AntStatus.processing,
      ),
    );
    if (words == null) return dot;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: part.metrics.xs,
      children: [
        dot,
        Flexible(
          child: DefaultTextStyle(
            style: part.text(part.type.base, part.ink(c.text)),
            child: words,
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(FlagProperty('dot', value: dot, ifTrue: 'dot'))
      ..add(EnumProperty<AntStatus>('status', status, defaultValue: null))
      ..add(EnumProperty<AntHue>('hue', hue, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// What [badge] says in words: its own name for a screen reader, or its figure;
/// null for a badge that shows nothing, and for any other widget. Not exported.
String? antBadgeWords(BuildContext context, Widget? badge) => switch (badge) {
  AntBadge(:final semanticLabel?) => semanticLabel,
  AntBadge(:final count?, dot: false, :final showZero)
      when count > 0 || showZero =>
    RawWidgetsLocalizations.of(context).formatDecimal(count),
  _ => null,
};

/// [sign] with [badge] on its corner; [sign] alone where [badge] is no figure
/// and no dot. Not exported.
Widget antBadged(Widget sign, Widget? badge) => switch (badge) {
  AntBadge(status: null, child: null, dot: true) => AntBadge.dot(
    shows: badge.count! > 0,
    hue: badge.hue,
    semanticLabel: badge.semanticLabel,
    style: badge.style,
    child: sign,
  ),
  AntBadge(status: null, child: null, :final count?) => AntBadge(
    count: count,
    overflowCount: badge.overflowCount,
    showZero: badge.showZero,
    size: AntSize.small,
    hue: badge.hue,
    semanticLabel: badge.semanticLabel,
    style: badge.style,
    child: sign,
  ),
  _ => sign,
};

// A figure that comes, past its size and back, and goes the same way.
class _Popping extends StatefulWidget {
  const _Popping({required this.shows, required this.child});

  final bool shows;
  final Widget child;

  @override
  State<_Popping> createState() => _PoppingState();
}

class _PoppingState extends State<_Popping>
    with SingleTickerProviderStateMixin {
  late final AnimationController _way = AnimationController(
    vsync: this,
    duration: antSlow,
    value: widget.shows ? 1 : 0,
  );
  // As it was when it was last seen: a 1, not the 0 it goes with.
  late Widget _seen = widget.child;

  @override
  void didUpdateWidget(_Popping old) {
    super.didUpdateWidget(old);
    if (widget.shows) _seen = widget.child;
    if (old.shows == widget.shows) return;
    if (rawReduceMotionOf(context)) {
      _way.value = widget.shows ? 1 : 0;
    } else {
      widget.shows ? _way.forward() : _way.reverse();
    }
  }

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _way,
    builder: (context, _) {
      if (_way.isDismissed) return const SizedBox.shrink();
      if (_way.isCompleted) return _seen;
      final t = _way.value;
      final scale = widget.shows
          ? antEaseOutBack.transform(t)
          : 1 - antEaseOutBack.transform(1 - t);
      return ExcludeSemantics(
        excluding: !widget.shows,
        child: Opacity(
          opacity: t,
          child: Transform.scale(scale: math.max(0, scale), child: _seen),
        ),
      );
    },
  );
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({
    required this.color,
    required this.size,
    required this.lives,
  });

  final Color color;
  final double size;
  final bool lives;

  @override
  Widget build(BuildContext context) {
    final dot = DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: SizedBox.square(dimension: size),
    );
    if (!lives) return dot;
    return AntTurning(
      duration: const Duration(milliseconds: 1200),
      builder: (context, turn) =>
          CustomPaint(foregroundPainter: _Ripple(color, turn), child: dot),
    );
  }
}

class _Ripple extends CustomPainter {
  const _Ripple(this.color, this.turn);

  final Color color;
  final double turn;

  @override
  void paint(Canvas canvas, Size size) {
    if (turn == 0) return;
    final t = Curves.easeInOut.transform(turn);
    final scale = 0.8 + 1.6 * t;
    canvas.drawCircle(
      size.center(Offset.zero),
      (size.width / 2 - 0.5) * scale,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = scale
        ..color = color.withValues(alpha: 0.5 * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(_Ripple old) => old.turn != turn || old.color != color;
}
