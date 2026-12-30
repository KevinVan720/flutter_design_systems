/// Confirmations nobody gives by accident: a knob slid along a track, and a
/// button held until it has filled.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../color.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../motion.dart';
import '../parts/cap_label.dart';
import '../parts/part_style.dart';
import '../parts/state_container.dart';
import '../parts/whole_words.dart';
import '../shape.dart';
import '../spacing.dart';
import '../theme.dart';
import 'loading.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a knob on a track, for a step that should never happen by
/// accident, like paying. The knob goes with the finger or the mouse and fills
/// the track behind it. At the end it confirms; let go before, it goes back.
///
/// [onConfirm] may return a Future: the knob shows the work, then a check, or
/// it goes back when it fails. Done stays done; to start again, give it a new
/// key.
///
/// Without sliding: press the knob, then the place that opens at the end of
/// the track. With the keyboard, the arrow keys and End move the knob and
/// Enter confirms at the end. In a right-to-left page it runs to the left.
///
/// ```dart
/// ExpressiveSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class ExpressiveSlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const ExpressiveSlideToConfirm({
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

  /// The icon on the knob; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: what the knob leaves behind it is in the
  /// danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// This slide's style, over [ExpressiveThemeData.confirmTheme].
  ///
  /// Reads only `backgroundColor` (what the knob leaves behind it),
  /// `foregroundColor` (the words), `textStyle` and `shape` (the track's).
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final height = RawControlBox.grownHeight(
      context,
      _height,
      t.type.titleMediumEmphasized,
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
    final t = context.expressiveTheme;
    final c = t.colors;
    final states = details.states;
    final own = ExpressivePartStyle(t.confirmTheme, style, states);
    final direction = Directionality.of(context);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final held = states.contains(WidgetState.pressed) && !settled;
    final run = _Run.of(c, own, danger: isDestructiveAction);
    final outline = own.shape ?? t.shapes.full;
    final words = t.type.titleMediumEmphasized.merge(own.textStyle);
    return ExpressiveFocusRingBox(
      focused: states.contains(WidgetState.focused),
      shape: outline,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: off
              ? c.onSurface.withValues(alpha: .1)
              : failed
              ? c.errorContainer
              : c.surfaceContainerHighest,
          shape: outline,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: LayoutBuilder(
            builder: (context, box) {
              final at = (box.maxWidth - height) * details.progress;
              // In the middle, clear of the knob at both ends; words longer
              // than that take the room up to the end the knob isn't at.
              final clear = height + ExpressiveSpacing.s8;
              final armed = details.isArmed;
              final atEnd = settled || armed && details.progress > 0.5;
              // Armed, the knob has stepped forward.
              final start = clear + (armed && !atEnd ? at : 0);
              final long =
                  _widthOf(context, details.label, words) +
                      (failed ? _signRoom(context) : 0) >
                  box.maxWidth - 2 * start;
              final before = !long
                  ? clear
                  : atEnd
                  ? ExpressiveSpacing.s24
                  : start;
              final after = long && !atEnd && !armed
                  ? ExpressiveSpacing.s24
                  : clear;
              Widget line(Color color) => Padding(
                padding: EdgeInsetsDirectional.only(
                  start: before,
                  end: after,
                  top: ExpressiveSpacing.s8,
                  bottom: ExpressiveSpacing.s8,
                ),
                child: ExcludeSemantics(
                  child: _Words(
                    details.label,
                    style: words.copyWith(color: color),
                    sign: failed ? RawGlyph.error : null,
                  ),
                ),
              );
              return Stack(
                alignment: Alignment.center,
                children: [
                  line(
                    off
                        ? c.onSurface.withValues(alpha: .38)
                        : failed
                        ? c.onErrorContainer
                        : own.foreground ?? c.onSurface,
                  ),
                  // What it leaves behind is a pill round the knob, as a chosen
                  // place's indicator.
                  if (details.progress > 0)
                    Positioned.fill(
                      child: ClipPath(
                        clipper: _Upto(at + height, outline, direction),
                        child: ColoredBox(
                          color: run.behind,
                          child: Center(child: line(run.behindWords)),
                        ),
                      ),
                    ),
                  if (armed)
                    PositionedDirectional(
                      end: _inset,
                      top: _inset,
                      bottom: _inset,
                      width: height - 2 * _inset,
                      child: const _EndPlace(),
                    ),
                  PositionedDirectional(
                    start: _inset + at,
                    top: _inset,
                    bottom: _inset,
                    width: height - 2 * _inset,
                    // A filled icon button: held, its corners tighten, as far as
                    // the round it stands in at the track's end leaves them room.
                    child: ExpressiveStateContainer(
                      states: settled
                          ? const {}
                          : ({...states}..remove(WidgetState.focused)),
                      shape: held
                          ? const ExpressiveCornerBorder.all(
                              ExpressiveCornerSize.fraction(.42),
                            )
                          : t.shapes.full,
                      color: off
                          ? c.onSurface.withValues(alpha: .12)
                          : run.fill,
                      contentColor: off
                          ? c.onSurface.withValues(alpha: .38)
                          : run.words,
                      child: Center(
                        child: switch (details.state) {
                          RawWorkState.working => _Busy(color: run.words),
                          final state => IconTheme.merge(
                            data: IconThemeData(
                              size: _sign,
                              color: off
                                  ? c.onSurface.withValues(alpha: .38)
                                  : run.words,
                              applyTextScaling: true,
                            ),
                            child: state == RawWorkState.done
                                ? const ExpressiveGlyph(RawGlyph.check)
                                : icon ??
                                      const ExpressiveGlyph(RawGlyph.forward),
                          ),
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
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
/// ExpressiveHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class ExpressiveHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const ExpressiveHoldToConfirm({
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

  /// The icon before the words; null: none.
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

  /// This button's style, over [ExpressiveThemeData.confirmTheme].
  ///
  /// Reads only `backgroundColor` (what fills it), `foregroundColor` (the
  /// words), `textStyle` and `shape` (at rest).
  final ExpressiveComponentThemeData? style;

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
    final t = context.expressiveTheme;
    final c = t.colors;
    final states = details.states;
    final own = ExpressivePartStyle(t.confirmTheme, style, states);
    final direction = Directionality.of(context);
    final state = details.state;
    final off = states.contains(WidgetState.disabled);
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final run = _Run.of(c, own, danger: isDestructiveAction);
    final danger = isDestructiveAction || state == RawWorkState.failed;
    final (rest, ink) = off
        ? (
            c.onSurface.withValues(alpha: .1),
            c.onSurface.withValues(alpha: .38),
          )
        : danger
        ? (c.errorContainer, c.onErrorContainer)
        : (c.secondaryContainer, c.onSecondaryContainer);
    final layer = off || share > 0
        ? null
        : t.stateLayers.layerOf(
            ink,
            states.intersection(const {WidgetState.hovered}),
          );
    final height = RawControlBox.grownHeight(
      context,
      _height,
      t.type.titleMediumEmphasized,
    );
    final words = t.type.titleMediumEmphasized.merge(own.textStyle);

    // The sign and the words, as wide as the words at rest, so that a word of
    // help in their place moves nothing beside the button.
    Widget content(Color color) {
      Widget glyph(Widget child) => IconTheme.merge(
        data: IconThemeData(size: _sign, color: color, applyTextScaling: true),
        child: child,
      );
      final sign = switch (state) {
        RawWorkState.waiting => icon == null ? null : glyph(icon!),
        RawWorkState.done => glyph(const ExpressiveGlyph(RawGlyph.check)),
        RawWorkState.failed => glyph(const ExpressiveGlyph(RawGlyph.error)),
        _ => _Busy(color: color),
      };
      Widget line(Widget? sign, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ExpressiveSpacing.s8,
        children: [
          ?sign,
          Flexible(
            child: _Words(text, style: words.copyWith(color: color)),
          ),
        ],
      );
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ExpressiveSpacing.s24,
          vertical: ExpressiveSpacing.s8,
        ),
        child: ExcludeSemantics(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(
                visible: false,
                child: line(
                  icon == null ? null : SizedBox(width: _signSize(context)),
                  label,
                ),
              ),
              line(sign, details.label),
            ],
          ),
        ),
      );
    }

    final round = own.shape ?? t.shapes.full;
    // Held, its corners tighten, as every button's do, and stay so while it
    // fills.
    return ExpressiveSpringShape(
      value: share > 0 && state == RawWorkState.waiting
          ? t.shapes.medium
          : round,
      motion: ExpressiveMotionKey.fastSpatial,
      builder: (context, value, _) {
        final shape = value is OutlinedBorder ? value : round;
        return ExpressiveFocusRingBox(
          focused: states.contains(WidgetState.focused),
          shape: shape,
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
            child: ColoredBox(
              color: layer == null ? rest : Color.alphaBlend(layer, rest),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: _holdWidth,
                  minHeight: height,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    content(own.foreground ?? ink),
                    if (share > 0)
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, box) => ClipPath(
                            clipper: _Upto(
                              box.maxWidth * share,
                              t.shapes.none,
                              direction,
                            ),
                            child: ColoredBox(
                              color: run.fill,
                              child: Center(child: content(run.words)),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A medium button's height, the room round the knob, and the least width of a
// button that is held.
const double _height = 56;
const double _inset = 4;
const double _holdWidth = 160;

// A sign beside the words or on the knob, at the reader's normal text size.
const double _sign = 24;

double _signSize(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(_sign);

// What a sign takes beside the words.
double _signRoom(BuildContext context) =>
    _signSize(context) + ExpressiveSpacing.s8;

// The knob and what fills the button, and what the knob leaves behind it.
@immutable
class _Run {
  const _Run(this.fill, this.words, this.behind, this.behindWords);

  factory _Run.of(
    ExpressiveColorScheme c,
    ExpressivePartStyle own, {
    required bool danger,
  }) {
    final roles = danger
        ? _Run(c.error, c.onError, c.errorContainer, c.onErrorContainer)
        : _Run(
            c.primary,
            c.onPrimary,
            c.primaryContainer,
            c.onPrimaryContainer,
          );
    final given = own.background;
    if (given == null) return roles;
    final behind = Color.lerp(c.surfaceContainerHighest, given, .3)!;
    Color on(Color color, Color ink) =>
        RawPalette.readableTone(ink, on: [color], ratio: 4.5);
    return _Run(given, on(given, roles.words), behind, on(behind, c.onSurface));
  }

  final Color fill, words, behind, behindWords;
}

// The loading indicator's shapes, in the place of a sign.
class _Busy extends StatelessWidget {
  const _Busy({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: _signSize(context),
      child: FittedBox(child: ExpressiveLoadingIndicator(color: color)),
    ),
  );
}

// The place at the end that confirms, once the knob was pressed.
class _EndPlace extends StatelessWidget {
  const _EndPlace();

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      builder: (context, shown, child) => Opacity(
        opacity: shown,
        child: Transform.scale(
          scale: rawReduceMotionOf(context) ? 1 : .6 + .4 * shown,
          child: child,
        ),
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: t.colors.tertiaryContainer,
          shape: t.shapes.full,
        ),
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(
              size: _sign,
              color: t.colors.onTertiaryContainer,
              applyTextScaling: true,
            ),
            child: const ExpressiveGlyph(RawGlyph.check),
          ),
        ),
      ),
    );
  }
}

// The words in the middle of a track or a button, on as many lines as large
// text takes, and set smaller before a word is broken in two.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final RawGlyph? sign;

  @override
  Widget build(BuildContext context) {
    final words = expressiveCapLabel(
      ExpressiveWholeWords(
        child: Text(text, textAlign: TextAlign.center, style: style),
      ),
    );
    if (sign == null) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ExpressiveSpacing.s8,
      children: [
        IconTheme.merge(
          data: IconThemeData(
            size: _sign,
            color: style.color,
            applyTextScaling: true,
          ),
          child: ExpressiveGlyph(sign!),
        ),
        Flexible(child: words),
      ],
    );
  }
}

// How wide [words] are on one line.
double _widthOf(BuildContext context, String words, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: words,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// [shape] from the start up to [at].
class _Upto extends CustomClipper<Path> {
  const _Upto(this.at, this.shape, this.direction);

  final double at;
  final OutlinedBorder shape;
  final TextDirection direction;

  @override
  Path getClip(Size size) => shape.getOuterPath(
    direction == TextDirection.rtl
        ? Rect.fromLTRB(size.width - at, 0, size.width, size.height)
        : Rect.fromLTRB(0, 0, at, size.height),
    textDirection: direction,
  );

  @override
  bool shouldReclip(_Upto old) =>
      old.at != at || old.shape != shape || old.direction != direction;
}
