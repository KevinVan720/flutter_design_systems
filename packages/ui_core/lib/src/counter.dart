/// A number whose digits change places as its value changes.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'swap.dart';

/// One letter of a [RawCounter] on its way, as a transition draws it: a digit,
/// a mark between them, a sign or a unit.
///
/// {@category Motion & haptics}
class RawCounterDetails extends RawSwapDetails {
  /// A letter's details, those of the [swap] it changes in; the counter makes
  /// them.
  RawCounterDetails(RawSwapDetails swap, {required this.place})
    : super(
        value: swap.value,
        presence: swap.presence,
        isLeaving: swap.isLeaving,
        isAhead: swap.isAhead,
        covered: () => swap.covered,
        room: () => swap.room,
      );

  /// Which place of the number it stands in, counted from the end of what
  /// [RawCounter.format] writes: 0 is the last letter, and marks and units
  /// have a place as well. In "1,284" the 4 is in place 0 and the comma in
  /// place 3.
  final int place;

  /// What is written there, the old letter while it leaves; empty where a
  /// place comes or goes.
  String get letter => value! as String;
}

/// Draws a letter of a [RawCounter] on its way in or out; [isUp] is whether
/// the number grew.
///
/// {@category Motion & haptics}
typedef RawCounterTransitionBuilder = Widget Function(
  BuildContext context,
  RawCounterDetails details,
  bool isUp,
  Widget child,
);

/// A number that rolls to its new value: a balance, a score, the items in a
/// basket. Only the places that change move, told apart from the end, so the
/// ones stay the ones as the number grows.
///
/// Each place is a [RawSwap] drawn on its way by [transitionBuilder]; a place
/// that comes or goes opens or closes its width. Digits are as wide as each
/// other. A number stands from left to right in every language.
///
/// A screen reader hears the value once, as [format] writes it, never the
/// digits on their way. Under Reduce Motion the new number fades in where it
/// stands.
///
/// ```dart
/// RawCounter(
///   value: points,
///   transitionBuilder: (context, details, isUp, child) =>
///       FadeTransition(opacity: details.presence, child: child),
/// )
/// ```
///
/// {@category Motion & haptics}
class RawCounter extends StatefulWidget {
  /// A counter at [value].
  const RawCounter({
    super.key,
    required this.value,
    required this.transitionBuilder,
    this.format,
    this.style,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.widthMotion,
  });

  /// The number.
  final num value;

  /// Writes the number, with the reader's marks and a unit; null: as Dart
  /// writes it.
  final String Function(num value)? format;

  /// The digits' style, over the [DefaultTextStyle].
  final TextStyle? style;

  /// How a digit comes and leaves.
  final RawMotion motion;

  /// How a place opens and closes its width, on a spring
  /// ([RawMotionPolicy.springOf]); null: as [motion].
  final RawMotion? widthMotion;

  /// Draws a digit on its way.
  final RawCounterTransitionBuilder transitionBuilder;

  @override
  State<RawCounter> createState() => _RawCounterState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(
        ObjectFlagProperty<String Function(num value)?>.has('format', format),
      )
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null))
      ..add(
        ObjectFlagProperty<RawCounterTransitionBuilder>.has(
          'transitionBuilder',
          transitionBuilder,
        ),
      )
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(
        DiagnosticsProperty<RawMotion>(
          'widthMotion',
          widthMotion,
          defaultValue: null,
        ),
      );
  }
}

class _RawCounterState extends State<RawCounter> {
  // As many places as the longest number had; those past the number are
  // empty. [_grown] of them are to open from nothing.
  late int _places = _letters.length;
  int _grown = 0;
  bool _isUp = true;

  List<String> get _letters {
    final value = widget.value;
    final text = widget.format?.call(value) ?? '$value';
    return text.characters.toList();
  }

  @override
  void didUpdateWidget(RawCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _isUp = widget.value > oldWidget.value;
    }
    final places = _letters.length;
    if (places > _places) {
      _grown = places - _places;
      _places = places;
      // The new places stand empty for a frame, then change.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _grown = 0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final letters = _letters;
    String at(int place) => place >= letters.length || place >= _places - _grown
        ? ''
        : letters[letters.length - 1 - place];
    return Semantics(
      label: letters.join(),
      excludeSemantics: true,
      child: DefaultTextStyle.merge(
        style: (widget.style ?? const TextStyle()).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        softWrap: false,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            for (var place = _places - 1; place >= 0; place--)
              RawSwap<String>(
                key: ValueKey(place),
                value: at(place),
                motion: widget.motion,
                sizeMotion: widget.widthMotion,
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                builder: (context, letter) => Text(letter),
                transitionBuilder: (context, details, child) =>
                    widget.transitionBuilder(
                      context,
                      RawCounterDetails(details, place: place),
                      _isUp,
                      child,
                    ),
              ),
          ],
        ),
      ),
    );
  }
}
