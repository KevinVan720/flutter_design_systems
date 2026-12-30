import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'spin.dart';

/// The state of an [AntProgress].
///
/// {@category Feedback}
enum AntProgressStatus {
  /// It is running.
  normal,

  /// It is running, with a light that moves along the bar.
  active,

  /// It is done; green.
  success,

  /// It has failed; red.
  exception,
}

enum _Shape { line, circle, dashboard }

/// A bar or a ring that shows how much of something is done, or only that it is
/// running when [value] is null.
///
/// For a small space, use an [AntSpin].
///
/// ```dart
/// AntProgress(value: 0.4, semanticLabel: 'Uploading')
/// ```
///
/// {@category Feedback}
class AntProgress extends StatelessWidget {
  /// A bar with [value], from 0 to 1.
  const AntProgress({
    super.key,
    required this.value,
    this.success,
    this.status,
    this.showInfo,
    this.size = AntSize.middle,
    this.thickness,
    this.steps,
    this.semanticLabel,
    this.style,
    this.info,
  }) : _shape = _Shape.line,
       dimension = null;

  /// A ring with [value], from 0 to 1.
  const AntProgress.circle({
    super.key,
    required this.value,
    this.success,
    this.status,
    this.showInfo,
    this.size = AntSize.middle,
    this.dimension,
    this.thickness,
    this.semanticLabel,
    this.style,
    this.info,
  }) : _shape = _Shape.circle,
       steps = null;

  /// A ring that is open at the bottom, with [value] from 0 to 1.
  const AntProgress.dashboard({
    super.key,
    required this.value,
    this.success,
    this.status,
    this.showInfo,
    this.size = AntSize.middle,
    this.dimension,
    this.thickness,
    this.semanticLabel,
    this.style,
    this.info,
  }) : _shape = _Shape.dashboard,
       steps = null;

  final _Shape _shape;

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// The share that is already complete, from 0 to 1, in green.
  final double? success;

  /// The state. When null, it is [AntProgressStatus.success] on a desktop once
  /// [value] is 1, else [AntProgressStatus.normal].
  final AntProgressStatus? status;

  /// Whether the percentage is shown; only on a desktop when null.
  final bool? showInfo;

  /// The size, on a desktop.
  final AntSize size;

  /// The width of a ring, instead of that of [size].
  final double? dimension;

  /// The thickness; by the size when null.
  final double? thickness;

  /// How many blocks the bar is divided into; null for one line.
  final int? steps;

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.progressStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the done part,
  /// `backgroundColor`, that of the rest, and `textStyle`.
  final AntStyle? style;

  /// What is shown instead of the percentage.
  final Widget? info;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: value,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, details) {
      final part = AntPart(
        context,
        [style, AntTheme.of(context).progressStyle],
        const {},
        size: size,
      );
      final share = details.fraction;
      final stands =
          status ??
          (share != null && share >= 1 && !part.isMobile
              ? AntProgressStatus.success
              : AntProgressStatus.normal);
      return ExcludeSemantics(
        child: _shape == _Shape.line
            ? _line(part, share, stands)
            : _ring(part, share, stands),
      );
    },
  );

  Color _ink(AntPart part, AntProgressStatus stands) {
    final c = part.colors;
    return part.look.foregroundColor ??
        switch (stands) {
          AntProgressStatus.success => c.success.base,
          AntProgressStatus.exception => c.error.base,
          _ => c.primary.base,
        };
  }

  Color _rail(AntPart part) =>
      part.look.backgroundColor ??
      (part.isMobile ? part.colors.border : part.colors.fillSecondary);

  // The share, or a sign once it is over.
  Widget? _words(AntPart part, double? share, AntProgressStatus stands) {
    if (info != null) return info;
    if (!(showInfo ?? !part.isMobile) || share == null) return null;
    final round = _shape != _Shape.line;
    if (!part.isMobile) {
      if (stands == AntProgressStatus.success) {
        return AntIcon(
          round ? AntIcons.checkOutlined : AntIcons.checkCircleFilled,
        );
      }
      if (stands == AntProgressStatus.exception) {
        return AntIcon(
          round ? AntIcons.closeOutlined : AntIcons.closeCircleFilled,
        );
      }
    }
    return Text(RawWidgetsLocalizations.of(part.context).formatPercent(share));
  }

  Color _wordsInk(AntPart part, AntProgressStatus stands) {
    final c = part.colors;
    return part.isMobile
        ? c.textTertiary
        : switch (stands) {
            AntProgressStatus.success => c.success.base,
            AntProgressStatus.exception => c.error.base,
            _ => c.text,
          };
  }

  Widget _line(AntPart part, double? share, AntProgressStatus stands) {
    final c = part.colors;
    final thick =
        thickness ?? (size == AntSize.small && !part.isMobile ? 6 : 8);
    final ink = _ink(part, stands), rail = _rail(part);
    final words = _words(part, share, stands);
    final Widget bar;
    if (steps case final steps?) {
      final lit = ((share ?? 0) * steps).round();
      bar = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          for (var i = 0; i < steps; i++)
            Flexible(
              child: AnimatedContainer(
                duration: rawReduceMotionOf(part.context)
                    ? Duration.zero
                    : antSlow,
                curve: Curves.ease,
                width: size == AntSize.small ? 2 : 14,
                height: thick,
                color: i < lit ? ink : rail,
              ),
            ),
        ],
      );
    } else {
      final round = BorderRadius.circular(thick);
      bar = RawClipRRect(
        borderRadius: round,
        child: ColoredBox(
          color: rail,
          child: SizedBox(
            height: thick,
            width: double.infinity,
            child: share == null
                ? _Running(ink, still: rawReduceMotionOf(part.context))
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      _Filled(
                        share: share,
                        color: ink,
                        corners: round,
                        runs: stands == AntProgressStatus.active,
                        light: c.container,
                      ),
                      if (success case final done?)
                        _Filled(
                          share: done,
                          color: c.success.base,
                          corners: round,
                          light: c.container,
                        ),
                    ],
                  ),
          ),
        ),
      );
    }
    if (words == null) return bar;
    final type = part.isMobile
        ? part.type.small.copyWith(height: antOwnLine)
        : (size == AntSize.small ? part.type.small : part.type.base).copyWith(
            height: 1,
          );
    final beside = DefaultTextStyle(
      style: part
          .text(type, _wordsInk(part, stands))
          .copyWith(color: _wordsInk(part, stands)),
      child: IconTheme.merge(
        data: IconThemeData(
          color: _wordsInk(part, stands),
          size: part.type.base.fontSize,
        ),
        child: words,
      ),
    );
    return Row(
      mainAxisSize: steps == null ? MainAxisSize.max : MainAxisSize.min,
      children: [
        steps == null ? Expanded(child: bar) : Flexible(child: bar),
        SizedBox(
          width: part.isMobile ? 8 : part.metrics.xs + (steps == null ? 0 : 2),
        ),
        part.isMobile
            ? ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 40),
                child: beside,
              )
            : beside,
      ],
    );
  }

  Widget _ring(AntPart part, double? share, AntProgressStatus stands) {
    final wide =
        dimension ??
        (part.isMobile
            ? 50.0
            : size == AntSize.small
            ? 60.0
            : 120.0);
    final thick =
        thickness ?? (part.isMobile ? 3.0 : math.max(3.0, wide * 0.06));
    // A tiny ring has no room for words.
    final words = wide <= 20 ? null : _words(part, share, stands);
    final ink = _ink(part, stands);
    final em = part.isMobile ? part.type.small.fontSize! : wide * 0.15 + 6;
    final open = _shape == _Shape.dashboard ? 75.0 : 0.0;
    Widget ring(double from, double share, double done) => CustomPaint(
      painter: _Ring(
        from: from,
        share: share,
        done: done,
        open: open,
        line: thick,
        rail: _rail(part),
        ink: ink,
        green: part.colors.success.base,
      ),
      child: SizedBox.square(
        dimension: wide,
        child: words == null
            ? null
            : Center(
                child: Padding(
                  padding: EdgeInsets.all(thick),
                  child: MediaQuery.withClampedTextScaling(
                    // It stays in the ring.
                    maxScaleFactor: 1.3,
                    child: DefaultTextStyle(
                      style: part
                          .text(part.type.base, part.colors.text)
                          .copyWith(
                            fontSize: em,
                            height: 1,
                            color:
                                stands == AntProgressStatus.normal ||
                                    stands == AntProgressStatus.active
                                ? part.colors.text
                                : _wordsInk(part, stands),
                          ),
                      textAlign: TextAlign.center,
                      child: IconTheme.merge(
                        data: IconThemeData(
                          color: _wordsInk(part, stands),
                          size: em * 14 / 12,
                        ),
                        child: words,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
    if (share == null) {
      return AntTurning(
        duration: const Duration(milliseconds: 1200),
        builder: (context, turn) => ring(turn, 0.25, 0),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(end: share),
      duration: rawReduceMotionOf(part.context)
          ? Duration.zero
          : part.isMobile
          ? const Duration(milliseconds: 350)
          : antSlow,
      curve: Curves.ease,
      builder: (context, now, _) => ring(0, now, math.min(now, success ?? 0)),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(PercentProperty('value', value))
      ..add(
        EnumProperty<AntProgressStatus>('status', status, defaultValue: null),
      )
      ..add(EnumProperty<AntSize>('size', size))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The filled part of a bar, with the light that runs along it.
class _Filled extends StatelessWidget {
  const _Filled({
    required this.share,
    required this.color,
    required this.corners,
    required this.light,
    this.runs = false,
  });

  final double share;
  final Color color, light;
  final BorderRadius corners;
  final bool runs;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: share.clamp(0.0, 1.0)),
    duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
    curve: antEaseInOutCirc,
    builder: (context, now, child) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: now,
      child: child,
    ),
    child: RawClipRRect(
      borderRadius: corners,
      child: ColoredBox(
        color: color,
        child: !runs || rawReduceMotionOf(context)
            ? null
            : AntTurning(
                duration: const Duration(milliseconds: 2400),
                builder: (context, turn) {
                  // A light of half its strength grows from the start and is
                  // gone when it is at the end.
                  final t = turn < 0.2
                      ? 0.0
                      : antEaseOutQuint.transform((turn - 0.2) / 0.8);
                  final seen = turn < 0.2
                      ? 0.1 + 0.4 * antEaseOutQuint.transform(turn / 0.2)
                      : 0.5 * (1 - t);
                  return FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: t,
                    child: ColoredBox(color: light.withValues(alpha: seen)),
                  );
                },
              ),
      ),
    ),
  );
}

// A piece that runs along a bar when nobody knows how far it is.
class _Running extends StatelessWidget {
  const _Running(this.color, {required this.still});

  final Color color;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget at(double from) =>
        CustomPaint(painter: _Piece(color, rtl ? 0.7 - from : from));
    if (still) return at(0.35);
    return AntTurning(
      duration: const Duration(milliseconds: 1600),
      builder: (context, turn) => at(-0.3 + 1.3 * antEaseInOut.transform(turn)),
    );
  }
}

class _Piece extends CustomPainter {
  const _Piece(this.color, this.from);

  final Color color;
  final double from;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * from, 0, size.width * 0.3, size.height),
      Radius.circular(size.height / 2),
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Piece old) => old.from != from || old.color != color;
}

class _Ring extends CustomPainter {
  const _Ring({
    required this.from,
    required this.share,
    required this.done,
    required this.open,
    required this.line,
    required this.rail,
    required this.ink,
    required this.green,
  });

  // Shares of the whole way round.
  final double from, share, done;

  // How many degrees are left out at the foot.
  final double open;
  final double line;
  final Color rail, ink, green;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(line / 2);
    final whole = (360 - open) / 180 * math.pi;
    final start = (open == 0 ? -90 : 90 + open / 2) / 180 * math.pi;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..strokeCap = StrokeCap.round;
    void arc(double share, Color color) {
      if (share <= 0) return;
      paint.color = color;
      share >= 1 && open == 0
          ? canvas.drawOval(box, paint)
          : canvas.drawArc(
              box,
              start + from * whole,
              math.min(1, share) * whole,
              false,
              paint,
            );
    }

    arc(1, rail);
    arc(share, ink);
    arc(done, green);
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.from != from ||
      old.share != share ||
      old.done != done ||
      old.open != open ||
      old.line != line ||
      old.rail != rail ||
      old.ink != ink ||
      old.green != green;
}
