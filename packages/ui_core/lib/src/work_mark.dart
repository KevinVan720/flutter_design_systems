/// A mark for work under way: waiting, working, needing its reader, paused,
/// done or failed, in one box, each state passing into the next.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';

/// Where a piece of work stands, for a [RawWorkMark].
///
/// {@category Data display}
enum RawWorkState {
  /// Not begun.
  waiting('Waiting'),

  /// Under way.
  working('Working'),

  /// Held up until its reader answers.
  needsYou('Needs you'),

  /// Held up by its reader, to go on later.
  paused('Paused'),

  /// Finished.
  done('Done'),

  /// Given up: something went wrong.
  failed('Failed');

  const RawWorkState(this.label);

  /// The state in words, in English.
  final String label;
}

/// What a [RawWorkMark]'s builder draws from.
///
/// The numbers change with every frame of a change: read them while painting,
/// and repaint with [repaint].
///
/// {@category Data display}
abstract interface class RawWorkMarkDetails {
  /// The state in force.
  RawWorkState get state;

  /// How much of [state]'s drawing shows now. At rest 1 for the state in
  /// force and 0 for the others; on the way from one to another the one's
  /// goes down as the other's comes up, from wherever they were. On a
  /// spring a share may pass 1 for a moment; none goes under 0.
  double shareOf(RawWorkState state);

  /// How far round the working state's drawing has turned, 0 to 1. It turns
  /// while the work is under way, holds where it is when the work pauses,
  /// and stands at 0 under Reduce Motion.
  double get turn;

  /// The question mark in the reader's script, for a drawing of
  /// [RawWorkState.needsYou]: `؟` in Arabic, Persian and Urdu, `?` elsewhere.
  String get questionMark;

  /// Tells each frame of a change or a turn.
  Listenable get repaint;
}

/// Draws a [RawWorkMark] from its details.
///
/// {@category Data display}
typedef RawWorkMarkBuilder = Widget Function(
  BuildContext context,
  RawWorkMarkDetails details,
);

/// A mark that says where a piece of work stands ([RawWorkState]): an upload,
/// a build, a step of a plan. [builder] draws the six states, each in a shape
/// of its own so none rests on colour, all in one box so a column of marks
/// lines up.
///
/// ## Moving
///
/// When [state] changes, [RawWorkMarkDetails.shareOf] passes from the old
/// state to the new on [motion], so one drawing can become the other: a ring
/// closes round a check. Changed half way, it goes on from there. While the
/// work is under way [RawWorkMarkDetails.turn] goes round once every
/// [turnTime]; nothing ticks in the other states.
///
/// Under Reduce Motion the drawings pass into each other within 150 ms and
/// nothing turns.
///
/// ## Screen reader
///
/// One node: the state in words, or [semanticLabel]. Beside words that say
/// it already, give an empty one and the mark is silent. A change isn't
/// announced.
///
/// ```dart
/// RawWorkMark(
///   state: RawWorkState.done,
///   builder: (context, details) => Text(details.state.label),
/// )
/// ```
///
/// {@category Data display}
class RawWorkMark extends StatefulWidget {
  /// A mark for work in [state].
  const RawWorkMark({
    super.key,
    required this.state,
    required this.builder,
    this.semanticLabel,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.turnTime = const Duration(seconds: 1),
  });

  /// Where the work stands.
  final RawWorkState state;

  /// Draws the mark.
  final RawWorkMarkBuilder builder;

  /// What a screen reader hears; null: the state in words; empty: nothing.
  final String? semanticLabel;

  /// How one state's drawing passes into the next.
  final RawMotion motion;

  /// The time of one turn while the work is under way.
  final Duration turnTime;

  @override
  State<RawWorkMark> createState() => _RawWorkMarkState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawWorkState>('state', state))
      ..add(ObjectFlagProperty<RawWorkMarkBuilder>.has('builder', builder))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(DiagnosticsProperty<Duration>('turnTime', turnTime));
  }
}

class _RawWorkMarkState extends State<RawWorkMark>
    with TickerProviderStateMixin
    implements RawWorkMarkDetails {
  // How far the change has gone, from the shares it set out from.
  late final AnimationController _change = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: widget.turnTime,
  );
  late List<double> _from = _only(widget.state);
  bool _still = false;

  @override
  String questionMark = '?';

  @override
  late final Listenable repaint = Listenable.merge([_change, _turn]);

  static const Set<String> _arabicScript = {
    'ar', 'ckb', 'fa', 'ps', 'sd', 'ug', 'ur', //
  };

  static List<double> _only(RawWorkState state) => [
    for (final s in RawWorkState.values) s == state ? 1 : 0,
  ];

  @override
  void initState() {
    super.initState();
    _change.addListener(_followTurn);
  }

  @override
  RawWorkState get state => widget.state;

  @override
  double shareOf(RawWorkState state) {
    final to = state == widget.state ? 1.0 : 0.0;
    final from = _from[state.index];
    return math.max(0, from + (to - from) * _change.value);
  }

  @override
  double get turn => _still ? 0 : _turn.value;

  @override
  void didUpdateWidget(RawWorkMark oldWidget) {
    super.didUpdateWidget(oldWidget);
    _turn.duration = widget.turnTime;
    if (widget.state == oldWidget.state) return;
    // The shares as they are now, still told by the old state.
    final at = _change.value;
    final to = _only(oldWidget.state);
    _from = [
      for (final (i, from) in _from.indexed)
        math.max(0, from + (to[i] - from) * at),
    ];
    final mode = RawMotionScope.of(context);
    _change.value = 0;
    widget.motion.drive(
      _change,
      1,
      mode: mode,
      effects: mode != RawMotionMode.full,
    );
  }

  // Turns while anything of the working state shows, unless paused.
  void _followTurn() {
    final turns =
        !_still &&
        (widget.state == RawWorkState.working ||
            (widget.state != RawWorkState.paused &&
                shareOf(RawWorkState.working) > 0));
    if (turns == _turn.isAnimating) return;
    turns ? _turn.repeat() : _turn.stop();
  }

  @override
  void dispose() {
    _change.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Read in build: iOS's Reduce Motion changes with a build alone.
    _still = rawReduceMotionOf(context);
    _followTurn();
    final language = Localizations.maybeLocaleOf(context)?.languageCode;
    questionMark = _arabicScript.contains(language) ? '؟' : '?';
    final label = widget.semanticLabel ?? widget.state.label;
    return Semantics(
      label: label.isEmpty ? null : label,
      child: ExcludeSemantics(child: widget.builder(context, this)),
    );
  }
}
