import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';

/// A name and what belongs to it, in a [NothingDescriptionList].
///
/// {@category Containers}
@immutable
class NothingDescription {
  /// The [details] of [term].
  const NothingDescription({required this.term, required this.details});

  /// The name, such as "Seat".
  final Widget term;

  /// What belongs to it, such as "14A".
  final Widget details;
}

/// Names with what belongs to each, such as the details of a booking. A value
/// is below its name where they don't fit beside each other.
///
/// ```dart
/// const NothingDescriptionList(
///   items: [
///     NothingDescription(term: Text('Room'), details: Text('Studio B')),
///     NothingDescription(term: Text('Booked by'), details: Text('Maya Reed')),
///   ],
/// )
/// ```
///
/// {@category Containers}
class NothingDescriptionList extends StatelessWidget {
  /// A list of [items].
  const NothingDescriptionList({
    super.key,
    required this.items,
    this.stacked = false,
    this.style,
  });

  /// The lines in their order.
  final List<NothingDescription> items;

  /// Whether the value is always below its name.
  final bool stacked;

  /// Its style, over [NothingThemeData.descriptionListStyle]: the text of the
  /// values and the space around a line.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).descriptionListStyle,
    ], const {});
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const NothingDivider(),
          MergeSemantics(
            child: Padding(
              padding: part.padding(const EdgeInsets.symmetric(vertical: 11)),
              child: _line(part, item),
            ),
          ),
        ],
      ],
    );
  }

  Widget _line(NothingPart part, NothingDescription item) {
    final c = part.colors;
    final type = part.type;
    final term = DefaultTextStyle(
      style: type.body.copyWith(color: c.inkMuted),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
