import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// One line of a [WeDescriptionList]: what it is, and what it says.
///
/// {@category Containers}
@immutable
class WeDescription {
  /// [details] about [term].
  const WeDescription({required this.term, required this.details});

  /// What it is about.
  final Widget term;

  /// What there is to say.
  final Widget details;
}

/// Names and what belongs to them, a line each: a booking, a file, an order. The
/// names stand at the start, and what is said at the end.
///
/// It goes under its name where the two have no room beside each other.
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

  /// The lines, from the top.
  final List<WeDescription> items;

  /// Whether what is said always goes under its name.
  final bool stacked;

  /// Its look over [WeThemeData.descriptionListStyle]: the words that are
  /// said, and the padding of a line.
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
