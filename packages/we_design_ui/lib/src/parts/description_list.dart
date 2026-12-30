import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A row of a [WeDescriptionList], with a name and a value.
///
/// {@category Containers}
@immutable
class WeDescription {
  /// A row with [term] and [details].
  const WeDescription({required this.term, required this.details});

  /// The name, such as "Order number".
  final Widget term;

  /// The value.
  final Widget details;
}

/// Names with their values, one row each, such as the details of an order.
///
/// ```dart
/// const WeDescriptionList(
///   items: [
///     WeDescription(term: Text('Room'), details: Text('Studio B')),
///     WeDescription(term: Text('Booked by'), details: Text('Maya Reed')),
///   ],
/// )
/// ```
///
/// {@category Containers}
class WeDescriptionList extends StatelessWidget {
  /// A list of [items].
  const WeDescriptionList({
    super.key,
    required this.items,
    this.stacked = false,
    this.style,
  });

  /// The rows, in order.
  final List<WeDescription> items;

  /// Whether the values are always below the names. Otherwise only those are
  /// that don't fit beside them.
  final bool stacked;

  /// Its style, over [WeThemeData.descriptionListStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, those of the values, and
  /// `padding`, that of a row.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).descriptionListStyle,
    ], const {});
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          MergeSemantics(
            child: Padding(
              padding: part.padding(const EdgeInsets.symmetric(vertical: 4)),
              child: _line(part, item),
            ),
          ),
      ],
    );
  }

  Widget _line(WePart part, WeDescription item) {
    final c = part.colors;
    final type = part.type;
    final term = DefaultTextStyle(style: type.secondary, child: item.term);
    final details = DefaultTextStyle(
      style: part
          .text(type.secondary, part.ink(c.ink))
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
