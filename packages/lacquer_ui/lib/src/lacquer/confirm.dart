/// Confirmations nobody gives by accident: a brass lid slid along its groove, the
/// lining showing behind it, and a plate the lining fills while it is held.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button_look.dart';
import 'corners.dart';
import 'fonts.dart';
import 'ground.dart';
import 'paint.dart';
import 'plate.dart';
import 'spring_value.dart';
import 'states.dart';
import 'theme.dart';
import 'whole_words.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// A groove's height, the room left round its lid, and the least width of a plate
// that is held.
const double _groove = 52, _rim = 4, _holdWidth = 176;

/// Slide to confirm: a brass lid in a groove of sunk lacquer, for a step that
/// should never happen by accident, like paying. The lid goes with the finger or
/// the mouse and leaves the groove's lining open behind it, shagreen; its outline
/// is inlaid where it ends. There it confirms; let go before, it slides shut.
///
/// [onConfirm] may return a Future: the lid shows the work, then a check, or it
/// slides shut when it fails. Done stays done; to start again, give it a new key.
///
/// Without sliding: press the lid, then the place inlaid at the end. With the
/// keyboard, the arrow keys and End move the lid and Enter confirms at the end. In
/// a right-to-left page it runs to the left.
///
/// ```dart
/// LacquerSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class LacquerSlideToConfirm extends StatelessWidget {
  /// A groove that says [label] and calls [onConfirm] at its end.
  const LacquerSlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The words in the groove: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The glyph on the lid; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: the lining is oxblood.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Overrides, over [LacquerThemeData.confirmStyle]: `fill` the lining,
  /// `foreground` the words still ahead of the lid, `edge` or `side` the
  /// groove's border.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = lacquerGrownHeight(context, _groove);
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: height,
      builder: (context, details) => _draw(context, details, height),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final atWork =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final (lining, onLining) = _liningOf(c, layered, isDestructiveAction);
    final direction = Directionality.of(context);
    final groove = lacquerShape(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final lid = height - 2 * _rim;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: LayoutBuilder(
        builder: (context, box) {
          final at = (box.maxWidth - height) * details.progress;
          // The lining ends under the lid, and at the groove's end once the lid is
          // there.
          final opened = details.progress <= 0
              ? 0.0
              : at + height * (1 + details.progress) / 2;
          final armed = details.isArmed;
          final atEnd = atWork || armed && details.progress > 0.5;
          // In the middle, clear of the lid at both ends; words longer than that
          // take the room up to the end the lid isn't at, set closer.
          final clear = height + _rim;
          final start = clear + (armed && !atEnd ? at : 0);
          final sign = failed ? _signRoom(context) : 0.0;
          var words = theme.textTheme.button.merge(layered.textStyle);
          final long =
              _width(context, details.label, words) + sign >
              box.maxWidth - 2 * start;
          if (long) words = words.copyWith(letterSpacing: 0.4);
          return LacquerSpringValue(
            value: armed ? 1 : 0,
            spring: theme.motion.focusSpring,
            spatial: false,
            builder: (context, place, child) => CustomPaint(
              painter: _GroovePainter(
                shape: groove,
                fill: off ? c.disabled : c.sunk,
                rim: off
                    ? BorderSide(
                        color: Color.lerp(c.background, c.text, 0.14)!,
                        width: theme.stroke,
                      )
                    : lacquerStateSide(layered, theme) ??
                          BorderSide(
                            color: layered.sideColor ?? c.lineStrong,
                            width: theme.stroke,
                          ),
                lining: lining,
                opened: opened,
                mark: Size.square(lid),
                markColor: off || long && !armed
                    ? const Color(0x00000000)
                    : c.metal,
                place: place,
                direction: direction,
              ),
              child: child,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ExcludeSemantics(
                  child: _SplitInk(
                    share: opened / box.maxWidth,
                    opened: onLining,
                    ahead: off
                        ? c.textDisabled
                        : failed
                        ? c.danger
                        : layered.foregroundColor ?? c.text,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: !long
                            ? clear
                            : atEnd
                            ? LacquerSpacing.medium
                            : start,
                        end: long && !atEnd && !armed
                            ? LacquerSpacing.medium
                            : clear,
                        top: LacquerSpacing.small,
                        bottom: LacquerSpacing.small,
                      ),
                      child: Center(
                        heightFactor: 1,
                        child: _Words(
                          details.label,
                          style: words,
                          sign: failed
                              ? lacquerGlyph(context, LacquerGlyph.invalid)
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: _rim + at,
                  width: lid,
                  height: lid,
                  child: _Lid(details: details, icon: icon),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a lacquer plate the lining fills from its start while it is
/// held, a string of brass at its front, for a step that should never happen by
/// accident, like deleting. Full, it confirms. Let go before, the lining runs back
/// and it says to keep holding.
///
/// [onConfirm] may return a Future: the plate shows the work, then a check, or says
/// that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// LacquerHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class LacquerHoldToConfirm extends StatelessWidget {
  /// A plate that says [label] and calls [onConfirm] once it is full.
  const LacquerHoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.duration = const Duration(milliseconds: 1100),
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The words on the plate: what holding does.
  final String label;

  /// Called once it is full; null turns it off. While the Future it returns
  /// runs, it can't be held again.
  final RawConfirmCallback? onConfirm;

  /// How long it is held.
  final Duration duration;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The glyph before the words; null: none.
  final Widget? icon;

  /// Whether it deletes something: its words are in the danger colour and
  /// oxblood fills it.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Overrides, over [LacquerThemeData.confirmStyle]: `fill` what fills it,
  /// `foreground` its glyph and words until it is full, `edge` or `side` its
  /// border.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => RawHoldToConfirm(
    label: label,
    workingLabel: workingLabel,
    doneLabel: doneLabel,
    duration: duration,
    onConfirm: onConfirm,
    onError: onError,
    focusNode: focusNode,
    autofocus: autofocus,
    builder: _draw,
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final state = details.state;
    final look = lacquerButtonLook(
      theme,
      LacquerButtonKind.lacquer,
      off: off,
      danger: isDestructiveAction || state == RawWorkState.failed,
    );
    final (lining, onLining) = _liningOf(c, layered, isDestructiveAction);
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final share = switch (state) {
      RawWorkState.waiting => details.progress,
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final words = theme.textTheme.button.merge(layered.textStyle);
    final sign = switch (state) {
      RawWorkState.waiting => icon,
      RawWorkState.working => const _Rays(),
      RawWorkState.done => lacquerGlyph(context, RawGlyph.check),
      _ => lacquerGlyph(context, LacquerGlyph.invalid),
    };
    return LacquerStateSprings(
      states: states,
      builder: (context, v, child) => RawTapTargetPadding(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _holdWidth,
            minHeight: lacquerGrownHeight(context, theme.metrics.controlHeight),
          ),
          child: Transform.translate(
            offset: Offset(0, v.press),
            child: CustomPaint(
              painter: _HeldPainter(
                plate: LacquerPlate(
                  shape: shape,
                  colors: c,
                  fill: look.fill,
                  edge: layered.sideColor ?? look.edge,
                  side: lacquerStateSide(layered, theme),
                  stroke: theme.stroke,
                  overlay: lacquerPlateOverlay(
                    v,
                    look.ink,
                    metal: c.metal,
                    sheen: theme.ornament.polish,
                    fill: look.fill,
                  ),
                ),
                over: LacquerPlate(
                  shape: shape,
                  colors: c,
                  stroke: theme.stroke,
                  inlayInset: theme.metrics.inlayInset,
                  trim: LacquerGroundScope.trimOf(context, theme.trim),
                  trimColor: off ? look.edge : look.inlay,
                  lines: share >= 1 ? onLining : look.lines,
                  linesT: v.focus,
                ),
                lining: lining,
                share: share,
                direction: Directionality.of(context),
              ),
              child: child,
            ),
          ),
        ),
      ),
      child: ExcludeSemantics(
        child: _SplitInk(
          share: share,
          opened: onLining,
          ahead: layered.foregroundColor ?? look.ink,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 22 + theme.density.paddingDelta,
              vertical: LacquerSpacing.small,
            ),
            // As wide as the words at rest, so that a word of help in their place
            // moves nothing beside the plate.
            child: Stack(
              alignment: Alignment.center,
              children: [
                Visibility.maintain(
                  visible: false,
                  child: _Words(label, style: words, sign: icon),
                ),
                _Words(details.label, style: words, sign: sign),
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
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: const Duration(milliseconds: 1100),
        ),
      )
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// What lies under a lid and fills a plate, and the text on it: shagreen, as a
// switch that is on, or oxblood.
(Color, Color) _liningOf(LacquerColors c, RawStyleOf layered, bool danger) {
  final given = layered.backgroundColor;
  if (given == null && danger) return c.dangerFill;
  final lining = given ?? c.shagreen;
  return (
    lining,
    RawPalette.mostReadable(
      [c.onLacquer, LacquerColors.light.text],
      on: [lining],
    ),
  );
}

// The lid: a square brass plate with a line inlaid, its arrow engraved. At work
// the look's rays turn on it, and done a check is cut.
class _Lid extends StatelessWidget {
  const _Lid({required this.details, required this.icon});

  final RawConfirmDetails details;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final off = states.contains(WidgetState.disabled);
    final ink = off ? c.textDisabled : c.onMetal;
    final size = MediaQuery.textScalerOf(context).scale(20);
    final done = details.state == RawWorkState.done;
    return LacquerStateSprings(
      states: states,
      builder: (context, v, child) => Transform.translate(
        offset: Offset(0, v.press),
        child: CustomPaint(
          painter: LacquerPlatePainter(
            LacquerPlate(
              shape: lacquerShape(theme, RawCorner.extraSmall),
              colors: c,
              fill: off ? Color.lerp(c.background, c.text, 0.12) : null,
              brass: off ? 0 : 1,
              edge: off ? const Color(0x00000000) : c.metalDark,
              stroke: theme.stroke,
              inlay: off ? const Color(0x00000000) : c.inlayOnMetal,
              inlayInset: theme.metrics.inlayInset,
              overlay: off
                  ? const Color(0x00000000)
                  : lacquerPlateOverlay(
                      v,
                      c.onMetal,
                      metal: c.metal,
                      brass: 1,
                      sheen: theme.ornament.polish,
                    ),
              lines: ink,
              linesT: v.focus,
            ),
            Directionality.of(context),
          ),
          child: child,
        ),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: ink, size: size),
        child: LacquerSpringValue(
          value: done ? 1 : 0,
          spring: theme.motion.toggleSpring,
          builder: (context, t, child) => CustomPaint(
            foregroundPainter: _CheckPainter(ink, t.clamp(0, 1), size * 1.3),
            child: child,
          ),
          child: Center(
            child: switch (details.state) {
              RawWorkState.working => const _Rays(),
              RawWorkState.done => null,
              _ => icon ?? lacquerGlyph(context, RawGlyph.forward),
            },
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter(this.color, this.t, this.size);

  final Color color;
  final double t;
  final double size;

  @override
  void paint(Canvas canvas, Size box) => lacquerPaintCheck(
    canvas,
    Rect.fromCenter(center: box.center(Offset.zero), width: size, height: size),
    color,
    t,
  );

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.color != color || old.t != t || old.size != size;
}

// The rays of work under way, in the colour and at the size of the glyphs there.
class _Rays extends StatelessWidget {
  const _Rays();

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context);
    return LacquerWorkMark(
      state: RawWorkState.working,
      size:
          (icons.size ?? 18) / MediaQuery.textScalerOf(context).scale(1) * 1.1,
      semanticLabel: '',
      style: LacquerStyle(backgroundColor: WidgetStatePropertyAll(icons.color)),
    );
  }
}

// Words over a lining that opens under them: in one colour as far as it reaches
// and in the other beyond.
class _SplitInk extends StatelessWidget {
  const _SplitInk({
    required this.share,
    required this.opened,
    required this.ahead,
    required this.child,
  });

  final double share;
  final Color opened;
  final Color ahead;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final split = share > 0 && share < 1;
    final color = split
        ? const Color(0xFF000000)
        : share <= 0
        ? ahead
        : opened;
    final words = IconTheme.merge(
      data: IconThemeData(
        color: color,
        size: MediaQuery.textScalerOf(context).scale(17),
      ),
      child: child,
    );
    if (!split) return words;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (box) => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [opened, opened, ahead, ahead],
        stops: [0, share, share, 1],
      ).createShader(box, textDirection: Directionality.of(context)),
      child: words,
    );
  }
}

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(17) + LacquerSpacing.small;

double _width(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: upperCaseFor(text, Localizations.maybeLocaleOf(context)),
      style: style,
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// The words in a groove or on a plate, in a button's capitals, on as many lines as
// large text takes, in the colour of the glyphs there.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = LacquerWholeWords(
      child: RawCapCenter(
        capHeightFactor: lacquerCapHeightFactor,
        child: lacquerCaps(
          Text(
            text,
            textAlign: TextAlign.center,
            style: style.copyWith(color: IconTheme.of(context).color),
          ),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sign case final sign?) ...[
          sign,
          const SizedBox(width: LacquerSpacing.small),
        ],
        Flexible(child: words),
      ],
    );
  }
}

// The groove: sunk lacquer, its lining open as far as the lid has gone, and the
// lid's outline inlaid where it ends, a lozenge at its heart. [place] turns the
// lozenge to a check: a press there confirms.
class _GroovePainter extends CustomPainter {
  const _GroovePainter({
    required this.shape,
    required this.fill,
    required this.rim,
    required this.lining,
    required this.opened,
    required this.mark,
    required this.markColor,
    required this.place,
    required this.direction,
  });

  final OutlinedBorder shape;
  final Color fill;
  final BorderSide rim;
  final Color lining;
  final double opened;
  final Size mark;
  final Color markColor;
  final double place;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final edge = rim.style == BorderStyle.none ? 0.0 : rim.width;
    if (edge > 0) {
      canvas.drawPath(
        shape.getOuterPath(rect, textDirection: direction),
        Paint()..color = rim.color,
      );
    }
    final inside = lacquerInside(shape, rect, edge, textDirection: direction);
    canvas
      ..drawPath(inside, Paint()..color = fill)
      ..save()
      ..clipPath(inside);
    final rtl = direction == TextDirection.rtl;
    if (opened > 0) {
      canvas.drawRect(
        rtl
            ? Rect.fromLTRB(size.width - opened, 0, size.width, size.height)
            : Rect.fromLTRB(0, 0, opened, size.height),
        Paint()..color = lining,
      );
    }
    // Sunk: the upper edge shades what lies under it.
    canvas
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width, edge + 4),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x38000000), Color(0x00000000)],
          ).createShader(Rect.fromLTWH(0, edge, size.width, 4)),
      )
      ..restore();
    if (markColor.a == 0) return;
    final centre = Offset(
      rtl ? _rim + mark.width / 2 : size.width - _rim - mark.width / 2,
      size.height / 2,
    );
    final end = Rect.fromCenter(
      center: centre,
      width: mark.width,
      height: mark.height,
    );
    lacquerPaintInlay(
      canvas,
      end,
      markColor.withValues(alpha: 0.45 + 0.55 * place),
      inset: 0,
    );
    final heart = markColor.withValues(alpha: 1 - place);
    if (heart.a > 0) {
      canvas.drawPath(
        lacquerLozengePath(centre, const Size(9, 13)),
        Paint()..color = heart,
      );
    }
    lacquerPaintCheck(canvas, end.deflate(mark.width * .2), markColor, place);
  }

  @override
  bool shouldRepaint(_GroovePainter old) =>
      old.shape != shape ||
      old.fill != fill ||
      old.rim != rim ||
      old.lining != lining ||
      old.opened != opened ||
      old.mark != mark ||
      old.markColor != markColor ||
      old.place != place ||
      old.direction != direction;
}

// A plate under what fills it, with its trim and its focus lines over both.
class _HeldPainter extends CustomPainter {
  const _HeldPainter({
    required this.plate,
    required this.over,
    required this.lining,
    required this.share,
    required this.direction,
  });

  final LacquerPlate plate;
  final LacquerPlate over;
  final Color lining;
  final double share;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    LacquerPlatePainter(plate, direction).paint(canvas, size);
    if (share > 0) {
      final rect = Offset.zero & size;
      final reach = size.width * math.min(1, share);
      final rtl = direction == TextDirection.rtl;
      final front = rtl ? size.width - reach : reach;
      canvas
        ..save()
        ..clipPath(
          lacquerInside(
            plate.shape,
            rect,
            plate.side?.width ?? plate.stroke,
            textDirection: direction,
          ),
        )
        ..drawRect(
          rtl
              ? Rect.fromLTRB(front, 0, size.width, size.height)
              : Rect.fromLTRB(0, 0, front, size.height),
          Paint()..color = lining,
        );
      if (share < 1) {
        canvas.drawRect(
          Rect.fromLTWH(front - 1, 0, 2, size.height),
          Paint()..color = plate.colors.metal,
        );
      }
      canvas.restore();
    }
    LacquerPlatePainter(over, direction).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_HeldPainter old) =>
      old.lining != lining ||
      old.share != share ||
      old.direction != direction ||
      LacquerPlatePainter(
        plate,
        direction,
      ).shouldRepaint(LacquerPlatePainter(old.plate, old.direction)) ||
      LacquerPlatePainter(
        over,
        direction,
      ).shouldRepaint(LacquerPlatePainter(old.over, old.direction));
}
