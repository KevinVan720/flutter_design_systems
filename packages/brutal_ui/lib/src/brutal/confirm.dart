/// Confirmations nobody gives by accident: a heavy block pushed to the end of its
/// track, and a button held down until it has sunk into its shadow.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart';
import 'shared/glyph_slot.dart';
import 'shared/state_rule.dart';
import 'shared/whole_words.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a heavy block pushed to the end of its track, its hard shadow
/// with it, for a step that should never happen by accident, like paying. The
/// track fills behind the block. At the end the block drops into its shadow and
/// it confirms; let go before, it goes back.
///
/// [onConfirm] may return a Future: the block shows the work and
/// then a check, or goes back when it fails. Done stays
/// done; to start again, give it a new key.
///
/// Without sliding: press the block, then its place at the end. With the
/// keyboard, the arrow keys and End move the block and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// BrutalSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class BrutalSlideToConfirm extends StatelessWidget {
  /// A track that asks for [label].
  const BrutalSlideToConfirm({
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

  /// The words in the track: what sliding does.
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

  /// Whether it takes something away: the block and the track behind it are red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [BrutalThemeData.confirmStyle].
  ///
  /// Reads only `fill` (the block), `foreground` (the words in the empty track), `edge`,
  /// `side`, `shape`, `borderRadius`, `corners`, `textStyle`, `depth` and `shadows`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final room = _Room.of(theme);
    final height = brutalGrownHeight(
      context,
      _block + room.vertical + 2 * (_inset + theme.borderWidth),
    );
    final extent = _blockWidth + room.horizontal + 2 * _inset;
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: extent + 2 * theme.borderWidth,
      builder: (context, details) =>
          _draw(context, details, height: height, extent: extent, room: room),
    );
  }

  Widget _draw(
    BuildContext context,
    RawConfirmDetails details, {
    required double height,
    required double extent,
    required _Room room,
  }) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final so = RawStyleOf([style, theme.confirmStyle], states);
    final direction = Directionality.of(context);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final rule = so.ruleColor(c) ?? (off ? c.disabled : theme.ruleColor);
    final words = theme.textTheme.label.merge(so.textStyle);
    final behind = isDestructiveAction ? c.danger : c.foreground;
    return BrutalSurface(
      clipBehavior: Clip.antiAlias,
      decoration: BrutalSurfaceDecoration(
        fill: c.surface,
        border: rule,
        foreground: c.foreground,
        borderWidth: so.side?.width,
        shape: so.outlineIn(theme),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height - 2 * theme.borderWidth),
        child: LayoutBuilder(
          builder: (context, box) {
            final at = (box.maxWidth - extent) * details.progress;
            // In the middle, clear of the block at both ends; words longer than
            // that take the room up to the end the block isn't at.
            final clear = extent + BrutalSpacing.tight;
            final armed = details.isArmed;
            final atEnd = settled || armed && details.progress > 0.5;
            // Armed, the block has stepped forward.
            final start = clear + (armed && !atEnd ? at : 0);
            final long =
                _widthOf(context, details.label, words) +
                    (failed ? _sign + BrutalSpacing.small : 0) >
                box.maxWidth - 2 * start;
            final before = !long
                ? clear
                : atEnd
                ? BrutalSpacing.medium
                : start;
            final after = long && !atEnd && !armed
                ? BrutalSpacing.medium
                : clear;
            Widget line(Color color) => Padding(
              padding: EdgeInsetsDirectional.only(
                start: before,
                end: after,
                top: BrutalSpacing.small,
                bottom: BrutalSpacing.small,
              ),
              child: ExcludeSemantics(
                child: _Words(
                  details.label,
                  style: words.copyWith(color: color),
                  sign: failed
                      ? brutalGlyph(context, RawGlyph.error, color: color)
                      : null,
                ),
              ),
            );
            // What is filled goes round the block, to its far side; it grows from
            // the start as the block leaves it.
            final reach = settled
                ? box.maxWidth
                : at + extent * math.min(1, details.progress / .08);
            return Stack(
              alignment: Alignment.center,
              children: [
                line(
                  off
                      ? c.disabled
                      : failed
                      ? c.danger
                      : so.foregroundColor ?? c.foreground,
                ),
                if (details.progress > 0) ...[
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: reach,
                    child: ColoredBox(color: behind),
                  ),
                  // The same words, turned over where it has come.
                  Positioned.fill(
                    child: ClipRect(
                      clipper: _Upto(reach, direction),
                      child: Center(
                        child: line(isDestructiveAction ? c.onDanger : c.paper),
                      ),
                    ),
                  ),
                ],
                if (armed)
                  PositionedDirectional(
                    end: _inset + room.right,
                    width: _blockWidth,
                    top: _inset + room.top,
                    bottom: _inset + room.bottom,
                    child: _seat(context),
                  ),
                PositionedDirectional(
                  start: _inset + room.left + at,
                  width: _blockWidth,
                  top: _inset + room.top,
                  bottom: _inset + room.bottom,
                  child: _slab(context, details, so),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // The place that confirms, once the block was pressed: a hole in the track,
  // ruled round, with a check in it.
  Widget _seat(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return BrutalSurface(
      decoration: BrutalSurfaceDecoration(
        fill: c.lead,
        border: theme.ruleColor,
        foreground: c.onColor(c.lead),
      ),
      child: Center(child: brutalGlyph(context, RawGlyph.check, size: _sign)),
    );
  }

  Widget _slab(BuildContext context, RawConfirmDetails details, RawStyleOf so) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final off = states.contains(WidgetState.disabled);
    final state = details.state;
    final settled = state == RawWorkState.working || state == RawWorkState.done;
    final fill =
        so.backgroundColor ??
        (off
            ? c.surface
            : isDestructiveAction
            ? c.danger
            : c.signal);
    final ink = off
        ? c.disabled
        : so.backgroundColor != null
        ? c.onColor(fill)
        : isDestructiveAction
        ? c.onDanger
        : c.onSignal;
    return AnimatedBrutalSurface(
      decoration: so.form(
        BrutalSurfaceDecoration(
          fill: fill,
          border: off ? c.disabled : theme.ruleColor,
          foreground: ink,
          shadow: off
              ? theme.shadowColor.withValues(alpha: 0)
              : theme.shadowColor,
          // Pushed, it keeps its shadow; at the end it drops into it.
          travel: settled ? 1 : 0,
          focus: states.contains(WidgetState.focused)
              ? theme.focusColorOn(c.foreground)
              : c.foreground.withValues(alpha: 0),
        ),
      ),
      child: Center(
        child: IconTheme.merge(
          data: const IconThemeData(size: _sign),
          child: switch (state) {
            RawWorkState.working => ExcludeSemantics(
              child: BrutalSpinner(size: _sign, color: ink),
            ),
            RawWorkState.done => brutalGlyph(context, RawGlyph.check),
            _ => icon ?? brutalGlyph(context, RawGlyph.forward),
          },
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a button that fills as it is held and sinks into its shadow the
/// further it gets, for a step that takes something away. Full, the shadow is gone
/// and it confirms; let go before, it runs back.
///
/// [onConfirm] may return a Future: the button shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// BrutalHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class BrutalHoldToConfirm extends StatelessWidget {
  /// A button that asks for [label].
  const BrutalHoldToConfirm({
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

  /// Whether it takes something away: its words, and what fills it, are red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [BrutalThemeData.confirmStyle].
  ///
  /// Reads only `fill` (what the button fills with), `foreground` (the words), `edge`,
  /// `side`, `shape`, `borderRadius`, `corners`, `textStyle`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final BrutalStyle? style;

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
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final state = details.state;
    final so = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final danger = isDestructiveAction || state == RawWorkState.failed;
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final fill = so.backgroundColor ?? (danger ? c.danger : c.foreground);
    final onFill = so.backgroundColor != null
        ? c.onColor(fill)
        : danger
        ? c.onDanger
        : c.paper;
    final ink = off
        ? c.disabled
        : so.foregroundColor ?? (danger ? c.danger : c.foreground);
    final held = states.contains(WidgetState.pressed) || share > 0;
    final hovered = states.contains(WidgetState.hovered) && !off;
    final words = theme.textTheme.label.merge(so.textStyle);

    Widget line(Color color) {
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon == null
              ? null
              : IconTheme.merge(
                  data: IconThemeData(color: color),
                  child: icon!,
                ),
        RawWorkState.done => brutalGlyph(context, RawGlyph.check, color: color),
        RawWorkState.failed => brutalGlyph(
          context,
          RawGlyph.error,
          color: color,
        ),
        _ => BrutalSpinner(size: _sign, color: color),
      };
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: BrutalSpacing.small,
        ),
        child: ExcludeSemantics(
          // As wide as the words at rest, so that a word of help in their place
          // moves nothing beside the button.
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(
                visible: false,
                child: _Words(
                  label,
                  style: words,
                  sign: icon == null ? null : const SizedBox.square(),
                ),
              ),
              _Words(
                details.label,
                style: words.copyWith(color: color),
                sign: sign,
              ),
            ],
          ),
        ),
      );
    }

    return brutalTapTarget(
      context,
      so,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: _holdWidth,
          minHeight: brutalGrownHeight(context, theme.controlHeight),
        ),
        child: AnimatedBrutalSurface(
          clipBehavior: Clip.antiAlias,
          decoration: so.form(
            BrutalSurfaceDecoration(
              fill: c.surface,
              border: off ? c.disabled : so.ruleColor(c) ?? theme.ruleColor,
              foreground: ink,
              shadow: off
                  ? theme.shadowColor.withValues(alpha: 0)
                  : theme.shadowColor,
              // A press takes it a little way in; the rest it sinks as it fills.
              travel: held
                  ? 0.25 + 0.75 * share
                  : hovered
                  ? 0.25
                  : 0,
              focus: states.contains(WidgetState.focused)
                  ? theme.focusColorOn(c.foreground)
                  : c.foreground.withValues(alpha: 0),
            ),
          ),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Center(widthFactor: 1, heightFactor: 1, child: line(ink)),
              if (share > 0)
                Positioned.fill(
                  child: ClipRect(
                    clipper: _Share(share, Directionality.of(context)),
                    child: ColoredBox(
                      color: fill,
                      child: Center(child: line(onFill)),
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// The block's size and the room round it in the track, a sign's side, and the
// least width of a button that is held.
const double _block = 40;
const double _blockWidth = 56;
const double _inset = BrutalSpacing.tight;
const double _sign = 20;
const double _holdWidth = 160;

// The room the hard shadow takes on each side of a block, the start on the left.
class _Room {
  const _Room(this.left, this.top, this.right, this.bottom);

  factory _Room.of(BrutalThemeData theme) {
    final cast = theme.shadow.offset;
    return _Room(
      math.max(0, -cast.dx),
      math.max(0, -cast.dy),
      math.max(0, cast.dx),
      math.max(0, cast.dy),
    );
  }

  final double left, top, right, bottom;

  double get horizontal => left + right;
  double get vertical => top + bottom;
}

// The words in the middle of a track or a button, on as many lines as large text
// takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = BrutalWholeWords(
      child: RawCapCenter(
        capHeightFactor: BrutalTheme.of(context).capHeightFactor,
        child: Text(text, textAlign: TextAlign.center, style: style),
      ),
    );
    final sign = this.sign;
    if (sign == null) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: BrutalSpacing.small,
      children: [
        SizedBox.square(
          dimension: _sign,
          child: IconTheme.merge(
            data: const IconThemeData(size: _sign),
            child: sign,
          ),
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

// The first [share] of a box, from the start.
class _Share extends CustomClipper<Rect> {
  const _Share(this.share, this.direction);

  final double share;
  final TextDirection direction;

  @override
  Rect getClip(Size size) => _Upto(size.width * share, direction).getClip(size);

  @override
  bool shouldReclip(_Share old) =>
      old.share != share || old.direction != direction;
}
