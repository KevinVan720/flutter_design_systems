/// Confirmations nobody gives by accident: a block slid along a track, and a
/// button held until it has filled.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'display.dart' show CarbonSpinner;
import 'icons.dart';
import 'layer.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a block on a track, for a step that should never happen by
/// accident, like paying. The block goes with the finger or the mouse and fills
/// the track behind it. At the end it confirms; let go before, it goes back.
///
/// [onConfirm] may return a Future: the block shows the work, then a check, or
/// it goes back when it fails. Done stays done; to start again, give it a new
/// key.
///
/// Without sliding: press the block, then the place that opens at the end of
/// the track. With the keyboard, the arrow keys and End move the block and
/// Enter confirms at the end. In a right-to-left page it runs to the left.
///
/// ```dart
/// CarbonSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
///
/// {@category Forms}
class CarbonSlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const CarbonSlideToConfirm({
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

  /// The words on the track: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The icon on the block; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: what the block leaves behind it is in the
  /// danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// This slide's style, over [CarbonThemeData.confirmStyle].
  /// Reads only `fill` (what the block leaves behind it), `foreground` (the
  /// words), `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle` and
  /// `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = carbonGrownHeight(
      context,
      CarbonTheme.of(context).controlHeight,
    );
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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final (run, onRun) = _runOf(
      c,
      layered,
      settled ? const {} : states,
      danger: isDestructiveAction,
    );
    // A field, as every place to do something in is.
    final track = carbonStyledDecoration(
      theme,
      layered,
      CarbonDecoration(
        fill: _fieldAt(c, CarbonLayer.levelOf(context)),
        rules: [
          CarbonLine(
            side: CarbonSide.bottom,
            color: off ? c.borderDisabled : c.borderStrong01,
          ),
        ],
      ),
      corners: const RawCorners.all(RawCorner.none),
      size: Size(320, height),
    ).copyWith(fill: _fieldAt(c, CarbonLayer.levelOf(context)));
    final direction = Directionality.of(context);
    return CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      child: CarbonFrame(
        decoration: track,
        child: ClipPath(
          clipper: CarbonDecorationClipper(track, direction),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: LayoutBuilder(
              builder: (context, box) {
                final at = (box.maxWidth - height) * details.progress;
                final armed = details.isArmed;
                // The words start after the block, as a button's do in it;
                // with the block at the end, at the start.
                final start = settled
                    ? CarbonSpacing.spacing05
                    : height + (armed ? at : 0) + CarbonSpacing.spacing05;
                final end = settled || armed
                    ? height + CarbonSpacing.spacing03
                    : CarbonSpacing.spacing05;
                Widget line(Color color) => Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: start,
                    end: end,
                    top: CarbonSpacing.spacing02,
                    bottom: CarbonSpacing.spacing02,
                  ),
                  child: ExcludeSemantics(
                    child: _Words(
                      details.label,
                      style: theme.textTheme.bodyCompact01
                          .merge(layered.textStyle)
                          .copyWith(color: color),
                      failed: failed,
                    ),
                  ),
                );
                return Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [
                    line(
                      off
                          ? c.textDisabled
                          : failed
                          ? c.textError
                          : layered.foregroundColor ?? c.textPrimary,
                    ),
                    if (details.progress > 0)
                      Positioned.fill(
                        child: ClipRect(
                          clipper: _Upto(at + height, direction),
                          // The same words on the run, where it has come.
                          child: ColoredBox(
                            color: run,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: line(onRun),
                            ),
                          ),
                        ),
                      ),
                    if (armed)
                      PositionedDirectional(
                        end: 0,
                        top: 0,
                        bottom: 0,
                        width: height,
                        child: const _EndPlace(),
                      ),
                    PositionedDirectional(
                      start: at,
                      top: 0,
                      bottom: 0,
                      width: height,
                      child: AnimatedContainer(
                        duration: rawReduceMotionOf(context)
                            ? Duration.zero
                            : CarbonMotion.fast01,
                        curve: CarbonMotion.standardCurve,
                        color: off ? c.buttonDisabled : run,
                        alignment: Alignment.center,
                        child: switch (details.state) {
                          RawWorkState.working => ExcludeSemantics(
                            child: CarbonSpinner(size: 16, color: onRun),
                          ),
                          final state => carbonIconAt(
                            state == RawWorkState.done
                                ? const CarbonIcon(CarbonIcons.checkmark)
                                : icon ??
                                      carbonGlyph(context, RawGlyph.forward),
                            size: MediaQuery.textScalerOf(context).scale(16),
                            color: off ? c.iconOnColorDisabled : onRun,
                          ),
                        },
                      ),
                    ),
                  ],
                );
              },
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
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a button that fills from its start while it is held, for a
/// step that should never happen by accident, like deleting. Full, it confirms.
/// Let go before, it empties again and says to keep holding.
///
/// [onConfirm] may return a Future: the button shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// CarbonHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
///
/// {@category Forms}
class CarbonHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const CarbonHoldToConfirm({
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

  /// The words on the button: what holding does.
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

  /// The icon at the button's end; null: none.
  final Widget? icon;

  /// Whether it deletes something: its words, and what fills it, are in the
  /// danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// This button's style, over [CarbonThemeData.confirmStyle].
  /// Reads only `fill` (what fills it), `foreground` (its icon and words),
  /// `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`, and
  /// `shadows`.
  final CarbonStyle? style;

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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final state = details.state;
    final off = states.contains(WidgetState.disabled);
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final (run, onRun) = _runOf(
      c,
      layered,
      const {},
      danger: isDestructiveAction,
    );
    // A tertiary button: its line and its words, and nothing on it yet.
    final ink = off
        ? c.textDisabled
        : layered.foregroundColor ??
              (isDestructiveAction || state == RawWorkState.failed
                  ? c.buttonDangerSecondary
                  : c.buttonTertiary);
    final own = layered.minimumSize?.height ?? theme.controlHeight;
    final height = carbonGrownHeight(context, own);
    final box = Size(_holdWidth, height);
    final frame =
        carbonStyledDecoration(
          theme,
          layered,
          CarbonDecoration(
            fill: states.contains(WidgetState.hovered) && !off && share == 0
                ? CarbonColors.mix(ink, .12, CarbonLayer.colorOf(context))
                : CarbonLayer.colorOf(context),
            edge: off ? c.buttonDisabled : ink,
            stroke: theme.stroke,
            radii: theme.radiiFor(const RawCorners.all(RawCorner.small), box),
          ),
          corners: const RawCorners.all(RawCorner.small),
          size: box,
        ).copyWith(
          fill: states.contains(WidgetState.hovered) && !off && share == 0
              ? CarbonColors.mix(ink, .12, CarbonLayer.colorOf(context))
              : CarbonLayer.colorOf(context),
        );
    final direction = Directionality.of(context);
    final glyph = MediaQuery.textScalerOf(context).scale(16);

    // The words at the start and the sign at the end, as in every Carbon
    // button; as wide as the words at rest, so that a word of help in their
    // place moves nothing beside the button.
    Widget content(Color color) {
      final words = theme.textTheme.bodyCompact01
          .merge(layered.textStyle)
          .copyWith(color: color);
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon == null ? null : carbonIconAt(icon!, size: glyph, color: color),
        RawWorkState.done => CarbonIcon(
          CarbonIcons.checkmark,
          size: glyph,
          color: color,
        ),
        RawWorkState.failed => carbonGlyph(
          context,
          RawGlyph.error,
          size: glyph,
          color: color,
        ),
        _ => CarbonSpinner(size: 16, color: color),
      };
      final block = (own - 18) / 2 - 4;
      return ExcludeSemantics(
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: CarbonSpacing.spacing05,
                end: CarbonSpacing.spacing05 * 3 + glyph,
                top: block,
                bottom: block,
              ),
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  Visibility.maintain(
                    visible: false,
                    child: _Words(label, style: words),
                  ),
                  _Words(details.label, style: words),
                ],
              ),
            ),
            if (sign != null)
              PositionedDirectional(
                end: CarbonSpacing.spacing05,
                top: 0,
                bottom: 0,
                child: Center(child: sign),
              ),
          ],
        ),
      );
    }

    return CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      filled: true,
      child: CarbonFrame(
        decoration: frame,
        child: ConstrainedBox(
          constraints: carbonConstraints(
            layered,
            minWidth: _holdWidth,
            minHeight: height,
          ),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              content(ink),
              if (share > 0)
                Positioned.fill(
                  child: ClipPath(
                    clipper: CarbonDecorationClipper(frame, direction),
                    child: LayoutBuilder(
                      builder: (context, box) => ClipRect(
                        clipper: _Upto(box.maxWidth * share, direction),
                        child: ColoredBox(
                          color: run,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: content(onRun),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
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
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}

// The least width of a button that is held.
const double _holdWidth = 176;

// A field's plane on the layer at [level].
Color _fieldAt(CarbonColors c, int level) =>
    [c.field01, c.field02, c.field03][level.clamp(0, 2)];

// What fills the track or the button, a primary button's colour, and the
// words' on it.
(Color, Color) _runOf(
  CarbonColors c,
  RawStyleOf layered,
  Set<WidgetState> states, {
  required bool danger,
}) {
  final pressed =
      states.contains(WidgetState.pressed) ||
      states.contains(WidgetState.dragged);
  final hovered = states.contains(WidgetState.hovered);
  final own = danger
      ? pressed
            ? c.buttonDangerActive
            : hovered
            ? c.buttonDangerHover
            : c.buttonDangerPrimary
      : pressed
      ? c.buttonPrimaryActive
      : hovered
      ? c.buttonPrimaryHover
      : c.buttonPrimary;
  final given = layered.backgroundColor;
  return given == null
      ? (own, c.textOnColor)
      : (
          given,
          RawPalette.readableTone(c.textOnColor, on: [given], ratio: 4.5),
        );
}

// The place at the end that confirms, once the block was pressed: a chosen
// tile's.
class _EndPlace extends StatelessWidget {
  const _EndPlace();

  @override
  Widget build(BuildContext context) {
    final c = CarbonTheme.of(context).colors;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : CarbonMotion.fast02,
      curve: CarbonMotion.entranceCurve,
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.layerSelected01,
          border: Border.all(color: c.borderInverse),
        ),
        child: Center(
          child: CarbonIcon(
            CarbonIcons.checkmark,
            size: MediaQuery.textScalerOf(context).scale(16),
            color: c.iconPrimary,
          ),
        ),
      ),
    );
  }
}

// The words of a track or a button, on as many lines as large text takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.failed = false});

  final String text;
  final TextStyle style;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final words = RawCapCenter(
      capHeightFactor: CarbonTheme.of(context).textTheme.textCapHeightFactor,
      child: Text(text, style: style),
    );
    if (!failed) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CarbonSpacing.spacing03,
      children: [
        carbonGlyph(context, RawGlyph.error, size: 16, color: style.color),
        Flexible(child: words),
      ],
    );
  }
}

// What is from the start up to [at].
class _Upto extends CustomClipper<Rect> {
  const _Upto(this.at, this.direction);

  final double at;
  final TextDirection direction;

  @override
  Rect getClip(Size size) => direction == TextDirection.rtl
      ? Rect.fromLTRB(size.width - at, 0, size.width, size.height)
      : Rect.fromLTRB(0, 0, at, size.height);

  @override
  bool shouldReclip(_Upto old) => old.at != at || old.direction != direction;
}
