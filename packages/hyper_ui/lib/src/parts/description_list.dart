import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';

/// One line of an [HyperDescriptionList]: what it is, and what it says.
///
/// {@category Containers}
@immutable
class HyperDescription {
  /// [details] about [term].
  const HyperDescription({required this.term, required this.details});

  /// What it is about.
  final Widget term;

  /// What there is to say.
  final Widget details;
}

/// Names and what belongs to them, a line each: a booking, a file, an order.
///
/// What is said goes under its name where the two have no room side by side.
///
/// ```dart
/// const HyperDescriptionList(
///   items: [
///     HyperDescription(term: Text('Room'), details: Text('Studio B')),
///     HyperDescription(term: Text('Booked by'), details: Text('Maya Reed')),
///   ],
/// )
/// ```
///
/// {@category Containers}
class HyperDescriptionList extends StatelessWidget {
  /// A list of [items].
  const HyperDescriptionList({
    super.key,
    required this.items,
    this.stacked = false,
    this.style,
  });

  /// The lines, from the top.
  final List<HyperDescription> items;

  /// Whether what is said always goes under its name.
  final bool stacked;

  /// Its look over [HyperThemeData.descriptionListStyle]: the words that are said, and the padding of a line.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).descriptionListStyle,
    ], const {});
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const HyperDivider(),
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

  Widget _line(HyperPart part, HyperDescription item) {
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
