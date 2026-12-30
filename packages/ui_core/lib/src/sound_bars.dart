/// A sound drawn as a row of bars, such as a voice message ([RawSoundBars]).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'motion.dart';
import 'slider.dart';

/// What [RawSoundBars.builder] gets to draw the bars.
///
/// {@category Data display}
@immutable
class RawSoundBarsDetails {
  /// Made by the [RawSoundBars].
  const RawSoundBarsDetails({
    required this.bars,
    required this.played,
    required this.shift,
    required this.states,
  });

  /// The height of each bar, from 0 to 1, in the order they are heard.
  final List<double> bars;

  /// How much has been played, from 0 to 1; always 1 while recording.
  final double played;

  /// How far to move the row towards its start while recording, from 0 to 1
  /// bar. It is 0 with Reduce Motion.
  final double shift;

  /// The states: hovered, focused (by the keyboard), dragged and disabled.
  final Set<WidgetState> states;
}

/// A sound drawn as a row of bars: a voice message to play, or one that is
/// being recorded ([RawSoundBars.recording]).
///
/// It doesn't play or record anything. Give it the [levels] of the sound and
/// the [position] of your player, and move the player in [onSeek]. It can be
/// used like a slider.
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
  /// A sound with [levels], played up to [position].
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

  /// A sound that is being recorded, now as loud as [level], from 0 to 1. A new
  /// bar appears ten times a second.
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

  /// How loud the sound is over its length, each from 0 to 1. Give as many as
  /// you like; one bar shows the loudest of several.
  final List<double> levels;

  /// How loud the sound is now, from 0 to 1; null if it isn't recording.
  final double? level;

  /// How far the sound has been played.
  final Duration position;

  /// The length of the sound.
  final Duration duration;

  /// Called with the position to play from; null disables seeking.
  final ValueChanged<Duration>? onSeek;

  /// The width of a bar with the gap after it.
  final double barExtent;

  /// The height of the row.
  final double height;

  /// The name for a screen reader; null uses
  /// [RawWidgetsLocalizations.voiceMessageLabel] or
  /// [RawWidgetsLocalizations.recordingLabel].
  final String? semanticLabel;

  /// Draws the bars.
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
