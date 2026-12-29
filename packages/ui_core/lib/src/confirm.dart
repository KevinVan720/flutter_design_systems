/// Confirmations nobody gives by accident: a knob slid to the end of its track
/// ([RawSlideToConfirm]) and a button held until it is full
/// ([RawHoldToConfirm]).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'haptics.dart';
import 'internal/announce.dart';
import 'internal/key_owner.dart';
import 'localizations.dart';
import 'motion.dart';
import 'work_mark.dart' show RawWorkState;

/// What a [RawSlideToConfirm] or a [RawHoldToConfirm] does once it is
/// confirmed; a [Future] is waited for.
///
/// {@category Controls}
typedef RawConfirmCallback = FutureOr<void> Function();

/// Hears what a confirmation failed with.
///
/// {@category Controls}
typedef RawConfirmErrorCallback = void Function(Object error, StackTrace stack);

/// What a [RawSlideToConfirm] or a [RawHoldToConfirm] is drawn from.
///
/// {@category Controls}
@immutable
class RawConfirmDetails {
  /// A confirmation's details; the widget makes them.
  const RawConfirmDetails({
    required this.state,
    required this.label,
    required this.progress,
    required this.isArmed,
    required this.states,
  });

  /// Where it stands: [RawWorkState.waiting] for its reader,
  /// [RawWorkState.working] while what it started runs, then
  /// [RawWorkState.done], or for a moment [RawWorkState.failed]. The other
  /// states do not come.
  final RawWorkState state;

  /// The words to show now: its label, a word of help for a moment ("Keep
  /// holding"), or what [state] says.
  final String label;

  /// How far it is: the knob's place along its track, or how full the button
  /// is, 0 to 1.
  final double progress;

  /// Whether a press on the place at its end confirms it now: the knob was
  /// pressed, not slid. Show the place while this is true.
  final bool isArmed;

  /// Its states: [WidgetState.pressed] while it is held,
  /// [WidgetState.focused] while its focus shows, [WidgetState.hovered],
  /// [WidgetState.disabled].
  final Set<WidgetState> states;
}

/// Draws a [RawSlideToConfirm] or a [RawHoldToConfirm].
///
/// {@category Controls}
typedef RawConfirmBuilder = Widget Function(
  BuildContext context,
  RawConfirmDetails details,
);

// How long the place at the end waits for its press, and how long a word of
// help or a failure shows.
const Duration _armedTime = Duration(seconds: 5);
const Duration _helpTime = Duration(milliseconds: 1500);
const Duration _failedTime = Duration(seconds: 3);
// How long a knob shows where to take hold.
const Duration _pointTime = Duration(milliseconds: 260);

// How the knob and the fill move: with less motion they are where they go at
// once.
RawMotionMode _modeOfMoves(BuildContext context) =>
    rawReduceMotionOf(context) ? RawMotionMode.off : RawMotionMode.full;

// What both share: the work, the words, the focus and the second way.
mixin _Confirming<W extends StatefulWidget> on State<W> {
  RawConfirmCallback? get onConfirm;
  RawConfirmErrorCallback? get onError;
  String get label;
  String? get workingLabel;
  String? get doneLabel;
  FocusNode? get givenNode;

  // Goes to the start again; [failed], because the work did.
  void goBack({bool failed = false});

  // The key presses it takes while it waits.
  KeyEventResult onKey(KeyEvent event);

  FocusNode? _ownNode;
  FocusNode get node => givenNode ?? (_ownNode ??= FocusNode(debugLabel: '$W'));
  late final RawFocusShown _focusWatch;
  bool _focusShown = false;

  RawWorkState work = RawWorkState.waiting;
  bool armed = false;
  bool pressed = false;
  bool _hovered = false;
  String? _help;
  Timer? _armedTimer, _helpTimer;
  final GlobalKey _end = GlobalKey();

  bool get enabled => onConfirm != null;

  /// Whether it can be moved, held or pressed now.
  bool get waits =>
      enabled && (work == RawWorkState.waiting || work == RawWorkState.failed);

  RawWidgetsLocalizations get words => RawWidgetsLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _focusWatch = RawFocusShown((shown) {
      if (mounted && shown != _focusShown) setState(() => _focusShown = shown);
    });
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (enabled || work == RawWorkState.working) return;
    if (armed || pressed) {
      disarm();
      pressed = false;
      goBack();
    }
  }

  @override
  void dispose() {
    _armedTimer?.cancel();
    _helpTimer?.cancel();
    _focusWatch.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  /// A new try: a failure is no longer said.
  void begin() {
    _helpTimer?.cancel();
    _help = null;
    if (work == RawWorkState.failed) work = RawWorkState.waiting;
  }

  /// Shows and says [text] in the place of the label, for [time] or until
  /// something else happens.
  void help(String text, {Duration? time}) {
    _helpTimer?.cancel();
    setState(() => _help = text);
    rawAnnounce(context, text, ownRegion: true);
    if (time == null) return;
    _helpTimer = Timer(time, () => setState(() => _help = null));
  }

  /// Offers the press on the place at the end; [byReader], to a screen reader,
  /// which goes there and is given its own time.
  void arm({required bool byReader}) {
    begin();
    _armedTimer?.cancel();
    setState(() => armed = true);
    if (byReader) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _end.currentContext?.findRenderObject()?.sendSemanticsEvent(
          const FocusSemanticEvent(),
        );
      });
    } else {
      _armedTimer = Timer(_armedTime, () {
        setState(disarm);
        goBack();
      });
    }
  }

  void disarm() {
    _armedTimer?.cancel();
    armed = false;
  }

  Future<void> confirm() async {
    final act = onConfirm;
    if (act == null || !waits) return;
    final failed = onError;
    begin();
    RawHaptics.of(context).thresholdCrossed?.call();
    setState(() {
      disarm();
      pressed = false;
    });
    try {
      final result = act();
      if (result is Future<void>) {
        if (mounted) {
          setState(() => work = RawWorkState.working);
          rawAnnounce(context, _label, ownRegion: true);
        }
        await result;
      }
    } on Object catch (error, stack) {
      if (mounted) {
        setState(() => work = RawWorkState.failed);
        rawAnnounce(context, _label, ownRegion: true);
        goBack(failed: true);
        _helpTimer = Timer(_failedTime, () => setState(begin));
      }
      if (failed != null) {
        failed(error, stack);
      } else {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'ui_core',
            context: ErrorDescription('while confirming "$label"'),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    setState(() => work = RawWorkState.done);
    rawAnnounce(context, _label, ownRegion: true);
  }

  String get _label => switch (work) {
    RawWorkState.working => workingLabel ?? words.workStateLabel(work),
    RawWorkState.done => doneLabel ?? words.workStateLabel(work),
    RawWorkState.failed => words.workStateLabel(work),
    _ => _help ?? label,
  };

  RawConfirmDetails detailsAt(double progress) => RawConfirmDetails(
    state: work,
    label: _label,
    progress: progress.clamp(0, 1),
    isArmed: armed,
    states: {
      if (!enabled && work == RawWorkState.waiting) WidgetState.disabled,
      if (_hovered && waits) WidgetState.hovered,
      if (_focusShown) WidgetState.focused,
      if (pressed) WidgetState.pressed,
    },
  );

  /// [face] and the [controls] over it as one button, with the place at the
  /// end, [endExtent] long, while it is [armed].
  Widget frame({
    required Widget face,
    required Widget controls,
    required double endExtent,
    required bool autofocus,
    required MouseCursor cursor,
  }) {
    final waiting = waits;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled || work != RawWorkState.waiting,
      label: _label,
      // Where the platform takes no announcements, a change of the words is
      // heard as a live region's.
      liveRegion:
          !(MediaQuery.maybeSupportsAnnounceOf(context) ?? false) &&
          (_help != null || work != RawWorkState.waiting),
      onTap: waiting && !armed ? () => arm(byReader: true) : null,
      child: Focus(
        focusNode: node,
        autofocus: autofocus,
        canRequestFocus: enabled || work != RawWorkState.waiting,
        onFocusChange: (on) {
          _focusWatch.onFocusChange(on);
          if (on || !waiting || armed) return;
          if (work == RawWorkState.waiting) setState(begin);
          goBack();
        },
        onKeyEvent: (_, event) => waits ? onKey(event) : KeyEventResult.ignored,
        child: MouseRegion(
          cursor: waiting ? cursor : MouseCursor.defer,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              ExcludeSemantics(child: face),
              if (waiting) Positioned.fill(child: controls),
              if (waiting && armed)
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: endExtent,
                  child: Semantics(
                    key: _end,
                    container: true,
                    button: true,
                    label: words.confirmButtonLabel,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: confirm,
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
}

/// A knob slid to the end of its track to confirm something that should not
/// happen by accident: a payment, an order.
///
/// ## Anatomy
///
/// [builder] draws the track, the words ([RawConfirmDetails.label]) and the
/// knob, [thumbExtent] wide with the room round it, at
/// [RawConfirmDetails.progress] of its way. The track takes the width it is
/// given, or 320 where nothing limits it, as in a [Row].
///
/// ## Confirming
///
/// The knob goes with the finger or the mouse and runs back when it is let go
/// too early; let go at the end, or thrown past the middle, it confirms.
/// [onConfirm] runs then; while its [Future] does, the state is
/// [RawWorkState.working], then [RawWorkState.done], which stays. When it
/// throws, the knob goes back and [onError] hears why. To begin again, give
/// the widget a new key.
///
/// A press on the track beside the knob confirms nothing: the knob shows where
/// to take hold, pressed for a moment and a step out of its place.
///
/// ## Without sliding
///
/// A press on the knob takes a step forward and offers a place at the end of
/// the track ([RawConfirmDetails.isArmed]); a press there confirms, and after
/// 5 seconds without one the knob goes back. A screen reader does the same:
/// the button first, then a button that says Confirm. With the keyboard the
/// arrow keys move the knob, End takes it to the end and Home back, and there
/// Enter or Space confirms. No single key or press does.
///
/// Its direction is the reader's.
///
/// ```dart
/// RawSlideToConfirm(
///   label: 'Slide to pay',
///   onConfirm: () async {},
///   thumbExtent: 56,
///   builder: (context, details) => SizedBox(
///     height: 56,
///     child: Stack(
///       children: [
///         Center(child: Text(details.label)),
///         Align(
///           alignment: AlignmentDirectional(details.progress * 2 - 1, 0),
///           child: const SizedBox.square(dimension: 56),
///         ),
///       ],
///     ),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawSlideToConfirm extends StatefulWidget {
  /// A knob to slide, which says [label].
  const RawSlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    required this.thumbExtent,
    required this.builder,
    this.workingLabel,
    this.doneLabel,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.motion = const RawMotion.spring(dampingRatio: .8, stiffness: 500),
  });

  /// What it does, in words ("Slide to pay $48.00").
  final String label;

  /// Runs once it is confirmed; null: it is disabled.
  final RawConfirmCallback? onConfirm;

  /// How wide the knob is along the track, with the room round it.
  final double thumbExtent;

  /// Draws it.
  final RawConfirmBuilder builder;

  /// The words while [onConfirm] runs; null:
  /// [RawWidgetsLocalizations]' "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// Hears what [onConfirm] threw; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// Its focus; null: its own. A node given is never disposed here.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// How the knob goes where no finger takes it; with less motion it is there
  /// at once.
  final RawMotion motion;

  @override
  State<RawSlideToConfirm> createState() => _RawSlideToConfirmState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(
        ObjectFlagProperty<RawConfirmCallback>(
          'onConfirm',
          onConfirm,
          ifNull: 'disabled',
        ),
      )
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(ObjectFlagProperty<RawConfirmBuilder>.has('builder', builder))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(DoubleProperty('thumbExtent', thumbExtent));
  }
}

class _RawSlideToConfirmState extends State<RawSlideToConfirm>
    with SingleTickerProviderStateMixin, _Confirming<RawSlideToConfirm> {
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
  )..addListener(() => setState(() {}));
  // Where the finger has taken the knob, past the ends too, so that it comes
  // back under the finger where it left.
  double _dragged = 0;
  // Where the arrow keys take it.
  double _keyed = 0;
  bool _past = false;
  // Whether a finger or a mouse is on the knob, from its press on.
  bool _held = false;
  // Whether the press going on began on the knob, not on the track beside it.
  bool _tapsKnob = false;
  // Runs while the knob shows where to take hold.
  Timer? _pointing;

  // From here on letting go confirms; a throw does from the middle on.
  static const double _near = .93;
  static const double _throwSpeed = 900;
  static const double _step = .1;
  // Its width where nothing limits it, as in a row.
  static const double _wide = 320;

  @override
  RawConfirmCallback? get onConfirm => widget.onConfirm;
  @override
  RawConfirmErrorCallback? get onError => widget.onError;
  @override
  String get label => widget.label;
  @override
  String? get workingLabel => widget.workingLabel;
  @override
  String? get doneLabel => widget.doneLabel;
  @override
  FocusNode? get givenNode => widget.focusNode;

  @override
  void dispose() {
    _pointing?.cancel();
    _at.dispose();
    super.dispose();
  }

  @override
  void begin() {
    if (_pointing != null) pressed = false;
    _pointing?.cancel();
    _pointing = null;
    super.begin();
  }

  void _go(double to) {
    _keyed = to;
    widget.motion.drive(_at, to, mode: _modeOfMoves(context));
  }

  @override
  void goBack({bool failed = false}) => _go(0);

  @override
  Future<void> confirm() {
    if (waits) _go(1);
    return super.confirm();
  }

  @override
  void arm({required bool byReader}) {
    super.arm(byReader: byReader);
    _go(_step);
  }

  void _start(DragStartDetails _) {
    begin();
    setState(() {
      disarm();
      pressed = true;
    });
    _past = false;
    _at.stop();
    _dragged = _at.value;
  }

  void _drag(DragUpdateDetails details) {
    final way = context.size!.width - widget.thumbExtent;
    if (way <= 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    _dragged += (rtl ? -1 : 1) * details.delta.dx / way;
    _at.value = _dragged.clamp(0, 1);
    final past = _at.value >= _near;
    if (past && !_past) RawHaptics.of(context).selectionChanged?.call();
    _past = past;
  }

  void _drop(DragEndDetails details) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final speed = (rtl ? -1 : 1) * (details.primaryVelocity ?? 0);
    setState(() => pressed = false);
    if (_at.value >= _near && speed > -_throwSpeed ||
        _at.value > .5 && speed > _throwSpeed) {
      unawaited(confirm());
    } else {
      goBack();
    }
  }

  void _cancel() {
    if (!pressed) return;
    setState(() => pressed = false);
    if (!armed) goBack();
  }

  void _press() {
    if (armed) {
      setState(disarm);
      goBack();
    } else {
      arm(byReader: false);
    }
  }

  // Answers a press on the track: the knob is what to take. Where the arrow
  // keys have brought it, it stays; under Reduce Motion it does not step out.
  void _point() {
    if (armed || pressed) return;
    final steps =
        _keyed == 0 && RawMotionScope.of(context) == RawMotionMode.full;
    setState(() {
      if (_keyed == 0) begin();
      pressed = true;
    });
    if (steps) widget.motion.drive(_at, _step);
    _pointing = Timer(_pointTime, () {
      _pointing = null;
      setState(() => pressed = false);
      if (steps) goBack();
    });
  }

  bool _onKnob(Offset at) {
    final way = context.size!.width - widget.thumbExtent;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final start = way * (rtl ? 1 - _at.value : _at.value);
    return at.dx >= start && at.dx <= start + widget.thumbExtent;
  }

  void _hold(bool held) {
    if (mounted && held != _held) setState(() => _held = held);
  }

  @override
  KeyEventResult onKey(KeyEvent event) {
    if (event is KeyUpEvent || isShortcutHeld) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      // Held on from before it stood at the end, a key confirms nothing.
      if (event is KeyDownEvent && _keyed == 1) unawaited(confirm());
      return KeyEventResult.handled;
    }
    final to = switch (key) {
      LogicalKeyboardKey.arrowRight => _keyed + (rtl ? -_step : _step),
      LogicalKeyboardKey.arrowLeft => _keyed + (rtl ? _step : -_step),
      LogicalKeyboardKey.arrowUp => _keyed + _step,
      LogicalKeyboardKey.arrowDown => _keyed - _step,
      LogicalKeyboardKey.end => 1.0,
      LogicalKeyboardKey.home => 0.0,
      LogicalKeyboardKey.escape when _keyed > 0 => 0.0,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    begin();
    setState(disarm);
    final before = _keyed;
    // A tenth ten times over is a hair short of the end.
    _go(to > 1 - _step / 2 ? 1 : (to < _step / 2 ? 0 : to));
    if (_keyed == 1 && before != 1) {
      help(words.pressToConfirmLabel(words.keyboardKeyEnter));
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => frame(
    autofocus: widget.autofocus,
    endExtent: widget.thumbExtent,
    cursor: MouseCursor.defer,
    // As wide as it may be, for the knob's way is measured by it.
    face: LimitedBox(
      maxWidth: _wide,
      child: SizedBox(
        width: double.infinity,
        child: widget.builder(context, detailsAt(_at.value)),
      ),
    ),
    controls: MouseRegion(
      // A quick hand is off the knob before a frame brings it there.
      cursor: _held
          ? SystemMouseCursors.grabbing
          : armed
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: (details) {
          _tapsKnob = _onKnob(details.localPosition);
          if (_tapsKnob) setState(() => pressed = true);
        },
        onTapUp: (_) {
          if (_tapsKnob) setState(() => pressed = false);
        },
        onTap: () => _tapsKnob ? _press() : _point(),
        onTapCancel: () => scheduleMicrotask(() {
          if (mounted && !_dragging) _cancel();
        }),
        child: Align(
          alignment: AlignmentDirectional(_at.value.clamp(0, 1) * 2 - 1, 0),
          child: SizedBox(
            width: widget.thumbExtent,
            height: double.infinity,
            child: MouseRegion(
              cursor: _held
                  ? SystemMouseCursors.grabbing
                  : SystemMouseCursors.grab,
              child: Listener(
                onPointerDown: (_) => _hold(true),
                onPointerUp: (_) => _hold(false),
                onPointerCancel: (_) => _hold(false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  dragStartBehavior: DragStartBehavior.down,
                  onHorizontalDragStart: (details) {
                    _dragging = true;
                    _start(details);
                  },
                  onHorizontalDragUpdate: _drag,
                  onHorizontalDragEnd: (details) {
                    _dragging = false;
                    _drop(details);
                  },
                  onHorizontalDragCancel: () {
                    _dragging = false;
                    _cancel();
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  bool _dragging = false;
}

/// A button held until it is full to confirm something that should not happen
/// by accident: deleting, leaving.
///
/// ## Anatomy
///
/// [builder] draws the button, its words ([RawConfirmDetails.label]) and how
/// full it is ([RawConfirmDetails.progress]).
///
/// ## Confirming
///
/// While a finger, a mouse, Enter or Space holds it, it fills in [duration];
/// full, it confirms. Let go before, it runs back and says to keep holding.
/// [onConfirm] and what follows are as in a [RawSlideToConfirm].
///
/// ## Screen reader
///
/// A button. Pressed, it offers a second one that says Confirm
/// ([RawConfirmDetails.isArmed]); that one confirms.
///
/// The filling is how far the hold has come, not decoration: it runs at the
/// same speed under Reduce Motion.
///
/// ```dart
/// RawHoldToConfirm(
///   label: 'Hold to delete',
///   onConfirm: () {},
///   builder: (context, details) => Opacity(
///     opacity: 1 - details.progress / 2,
///     child: Text(details.label),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawHoldToConfirm extends StatefulWidget {
  /// A button to hold, which says [label].
  const RawHoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    required this.builder,
    this.duration = const Duration(milliseconds: 1100),
    this.workingLabel,
    this.doneLabel,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.motion = const RawMotion.timed(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOut,
    ),
  });

  /// What it does, in words ("Hold to delete").
  final String label;

  /// Runs once it is confirmed; null: it is disabled.
  final RawConfirmCallback? onConfirm;

  /// Draws it.
  final RawConfirmBuilder builder;

  /// How long it is held.
  final Duration duration;

  /// The words while [onConfirm] runs; null:
  /// [RawWidgetsLocalizations]' "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// Hears what [onConfirm] threw; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// Its focus; null: its own. A node given is never disposed here.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// How it runs back; with less motion it is back at once.
  final RawMotion motion;

  @override
  State<RawHoldToConfirm> createState() => _RawHoldToConfirmState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(
        ObjectFlagProperty<RawConfirmCallback>(
          'onConfirm',
          onConfirm,
          ifNull: 'disabled',
        ),
      )
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(ObjectFlagProperty<RawConfirmBuilder>.has('builder', builder))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(DiagnosticsProperty<Duration>('duration', duration));
  }
}

class _RawHoldToConfirmState extends State<RawHoldToConfirm>
    with SingleTickerProviderStateMixin, _Confirming<RawHoldToConfirm> {
  // Keeps its time under Reduce Motion, where Flutter would run it twenty
  // times as fast and a touch would confirm.
  late final AnimationController _full = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addListener(() => setState(() {}));
  LogicalKeyboardKey? _heldKey;

  @override
  RawConfirmCallback? get onConfirm => widget.onConfirm;
  @override
  RawConfirmErrorCallback? get onError => widget.onError;
  @override
  String get label => widget.label;
  @override
  String? get workingLabel => widget.workingLabel;
  @override
  String? get doneLabel => widget.doneLabel;
  @override
  FocusNode? get givenNode => widget.focusNode;

  @override
  void dispose() {
    _full.dispose();
    super.dispose();
  }

  @override
  void goBack({bool failed = false}) {
    _heldKey = null;
    pressed = false;
    if (_full.value > 0) {
      widget.motion.drive(_full, 0, mode: _modeOfMoves(context));
    }
  }

  void _hold() {
    if (pressed || !waits) return;
    begin();
    setState(() {
      disarm();
      pressed = true;
    });
    unawaited(
      _full.animateTo(1, duration: widget.duration * (1 - _full.value)).then((
        _,
      ) {
        if (mounted && pressed) unawaited(confirm());
      }),
    );
  }

  // Let go; [early], by its reader and not by a scroll that took the finger.
  void _letGo({bool early = true}) {
    if (!pressed) return;
    setState(goBack);
    if (early) help(words.keepHoldingLabel, time: _helpTime);
  }

  @override
  Future<void> confirm() {
    if (waits) _full.value = 1;
    return super.confirm();
  }

  @override
  KeyEventResult onKey(KeyEvent event) {
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.enter &&
        key != LogicalKeyboardKey.numpadEnter &&
        key != LogicalKeyboardKey.space) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent && isShortcutHeld) return KeyEventResult.ignored;
    if (event is KeyDownEvent && !pressed) {
      _hold();
      _heldKey = key;
    } else if (event is KeyUpEvent && _heldKey == key) {
      _letGo();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => frame(
    autofocus: widget.autofocus,
    endExtent: 48,
    cursor: SystemMouseCursors.click,
    face: widget.builder(context, detailsAt(_full.value)),
    controls: RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        // Won soon after the press, so that a scroll takes the finger only if
        // it moves at once.
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(
                duration: const Duration(milliseconds: 150),
                debugOwner: this,
              ),
              (press) => press
                ..onLongPressDown = ((_) => _hold())
                ..onLongPressCancel = _letGo
                ..onLongPressMoveUpdate = (details) {
                  final near = (Offset.zero & context.size!).inflate(
                    kTouchSlop,
                  );
                  if (!near.contains(details.localPosition)) {
                    _letGo(early: false);
                  }
                }
                ..onLongPressEnd = ((_) => _letGo()),
            ),
      },
    ),
  );
}
