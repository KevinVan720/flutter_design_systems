/// Sound as a row of bars: heard so far and still to come, or coming in now.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'motion.dart';
import 'slider.dart';

/// Paints a [RawSoundBars] from its details.
///
/// {@category Data display}
@immutable
class RawSoundBarsDetails {
  /// The bars' details; the part makes them.
  const RawSoundBarsDetails({
    required this.bars,
    required this.played,
    required this.shift,
    required this.states,
  });

  /// Each bar's level, 0 to 1, first to last in the order they are heard.
  final List<double> bars;

  /// How much has been heard, 0 to 1 of the whole row; 1 while recording.
  final double played;

  /// How far the row has moved toward its start since the last bar came in
  /// while recording, 0 to 1 of a bar and its gap; 0 otherwise and under
  /// Reduce Motion.
  final double shift;

  /// Hovered, focused, dragged or disabled, as a slider.
  final Set<WidgetState> states;
}

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([RawSoundBars.recording]). It plays and records nothing itself:
/// give it the [levels] and where the player stands.
///
/// As many bars as fit the width are drawn by [builder], each the loudest of
/// the levels it stands for. A press, a drag, the arrow keys (a second) and
/// the page keys (five) move through it when [onSeek] is given, as a
/// [RawSlider]; the row runs with the reading direction. A screen reader
/// hears the time and the length.
///
/// While recording, a bar comes in at the end ten times a second at the
/// `level` given last and the others move over; under Reduce Motion they
/// change places without moving.
///
/// ```dart
/// RawSoundBars(
///   levels: message.levels,
///   position: player.position,
///   duration: message.length,
///   onSeek: player.seek,
///   builder: (context, details) => Text('${details.bars.length} bars'),
/// )
/// ```
///
/// {@category Data display}
class RawSoundBars extends StatefulWidget {
  /// Sound of [levels], heard as far as [position].
  const RawSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    required this.builder,
    this.onSeek,
    this.barExtent = 5,
    this.height = 32,
    this.semanticLabel,
  }) : level = null;

  /// Sound coming in now, at [level], 0 to 1.
  const RawSoundBars.recording({
    super.key,
    required double this.level,
    required this.builder,
    this.barExtent = 5,
    this.height = 32,
    this.semanticLabel,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud it is through its length, 0 to 1.
  final List<double> levels;

  /// How loud it is now, while recording.
  final double? level;

  /// Where the player stands.
  final Duration position;

  /// The whole length.
  final Duration duration;

  /// Told where to play from; null: it can't be moved through.
  final ValueChanged<Duration>? onSeek;

  /// A bar's width and the gap after it.
  final double barExtent;

  /// The row's height.
  final double height;

  /// What a screen reader calls it; null: a voice message, or a recording
  /// ([RawWidgetsLocalizations.voiceMessageLabel],
  /// [RawWidgetsLocalizations.recordingLabel]).
  final String? semanticLabel;

  /// Paints the bars.
  final Widget Function(BuildContext context, RawSoundBarsDetails details)
  builder;

  @override
  State<RawSoundBars> createState() => _RawSoundBarsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('levels', levels.length))
      ..add(DoubleProperty('level', level, defaultValue: null))
      ..add(DiagnosticsProperty<Duration>('position', position))
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(ObjectFlagProperty<ValueChanged<Duration>?>.has('onSeek', onSeek))
      ..add(DoubleProperty('barExtent', barExtent))
      ..add(DoubleProperty('height', height))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _RawSoundBarsState extends State<RawSoundBars>
    with SingleTickerProviderStateMixin {
  static const Duration _each = Duration(milliseconds: 100);

  // As many bars as the widest row shows.
  static const int _most = 400;

  late final Ticker _ticker = createTicker(_tick);

  // While recording: the levels heard, how many were taken, and how far the
  // next one has come.
  final List<double> _heard = [];
  int _taken = 0;
  double _shift = 0;

  @override
  void initState() {
    super.initState();
    if (widget.level != null) _ticker.start();
  }

  @override
  void didUpdateWidget(RawSoundBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    final records = widget.level != null;
    if (records == _ticker.isActive) return;
    if (records) {
      _heard.clear();
      _taken = 0;
      _ticker.start();
    } else {
      _ticker.stop();
    }
  }

  void _tick(Duration elapsed) {
    final taken = elapsed.inMicroseconds ~/ _each.inMicroseconds;
    final still = rawReduceMotionOf(context);
    if (taken == _taken && still) return;
    setState(() {
      if (taken > _taken) _heard.add(widget.level!.clamp(0.0, 1.0));
      if (_heard.length > _most) _heard.removeAt(0);
      _taken = taken;
      _shift = still
          ? 0
          : elapsed.inMicroseconds / _each.inMicroseconds - taken;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  // [count] bars of the levels, each the loudest of its share.
  List<double> _barsIn(int count) {
    if (widget.level != null) {
      final silent = math.max(0, count - _heard.length);
      return [
        for (var i = 0; i < silent; i++) 0,
        ..._heard.skip(math.max(0, _heard.length - count)),
      ];
    }
    final levels = widget.levels;
    if (levels.isEmpty) return List.filled(count, 0);
    return [
      for (var i = 0; i < count; i++)
        () {
          final from = i * levels.length ~/ count;
          final to = math.max(from + 1, (i + 1) * levels.length ~/ count);
          var loudest = 0.0;
          for (var at = from; at < to; at++) {
            loudest = math.max(loudest, levels[at]);
          }
          return loudest.clamp(0.0, 1.0);
        }(),
    ];
  }

  Widget _bars(double played, Set<WidgetState> states) => LayoutBuilder(
    builder: (context, room) => widget.builder(
      context,
      RawSoundBarsDetails(
        bars: _barsIn(math.max(1, room.maxWidth ~/ widget.barExtent)),
        played: played,
        shift: _shift,
        states: states,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    if (widget.level != null) {
      return Semantics(
        label: widget.semanticLabel ?? words.recordingLabel,
        child: SizedBox(height: widget.height, child: _bars(1, const {})),
      );
    }
    final whole = math.max(1, widget.duration.inMilliseconds).toDouble();
    final at = widget.position.inMilliseconds.toDouble().clamp(0.0, whole);
    final onSeek = widget.onSeek;
    return RawSlider(
      value: at,
      max: whole,
      step: math.min(1000, whole),
      pageStep: math.min(5000, whole),
      thumbSize: Size(0, widget.height),
      semanticLabel: widget.semanticLabel ?? words.voiceMessageLabel,
      semanticFormatterCallback: (value) => words.playbackPositionLabel(
        Duration(milliseconds: value.round()),
        widget.duration,
      ),
      onChanged: onSeek == null
          ? null
          : (value) => onSeek(Duration(milliseconds: value.round())),
      trackBuilder: (context, details) =>
          _bars(details.fraction, details.states),
    );
  }
}
