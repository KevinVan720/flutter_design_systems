import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';

/// A name and what belongs to it, in a [OneDescriptionList].
///
/// {@category Containers}
@immutable
class OneDescription {
  /// The [details] of [term].
  const OneDescription({required this.term, required this.details});

  /// The name, such as "Seat".
  final Widget term;

  /// What belongs to it, such as "14A".
  final Widget details;
}

/// Names with what belongs to each, such as the details of a booking. A value is below its name where they don't fit
/// beside each other.
///
/// ```dart
/// const OneDescriptionList(
///   items: [
///     OneDescription(term: Text('Room'), details: Text('Studio B')),
///     OneDescription(term: Text('Booked by'), details: Text('Maya Reed')),
///   ],
/// )
/// ```
///
/// {@category Containers}
class OneDescriptionList extends StatelessWidget {
  /// A list of [items].
  const OneDescriptionList({
    super.key,
    required this.items,
    this.stacked = false,
    this.style,
  });

  /// The lines in their order.
  final List<OneDescription> items;

  /// Whether the value is always below its name.
  final bool stacked;

  /// Its style, over [OneThemeData.descriptionListStyle]: the text of the values and the space around a line.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).descriptionListStyle,
    ], const {});
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const OneDivider(),
          MergeSemantics(
            child: Padding(
              padding: part.padding(const EdgeInsets.symmetric(vertical: 13)),
              child: _line(part, item),
            ),
          ),
        ],
      ],
    );
  }

  Widget _line(OnePart part, OneDescription item) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final term = DefaultTextStyle(
      style: type.secondary.copyWith(color: c.inkMuted),
      child: item.term,
    );
    final details = DefaultTextStyle(
      style: part
          .text(type.body, part.ink(c.ink))
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      child: item.details,
    );
    if (!stacked) {
      return RawBesideOrUnder(
        spacing: 16,
        underSpacing: 2,
        end: details,
        child: term,
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [term, const SizedBox(height: 2), details],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('stacked', value: stacked, ifTrue: 'stacked'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
