import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';
import 'section_header.dart';

/// Rows that belong together, on one quiet panel, with a name over it and a
/// note under it.
///
/// ```dart
/// AuroraListGroup(
///   header: const Text('Reminders'),
///   footer: const Text('Sent at nine in the morning.'),
///   children: [
///     for (final day in days)
///       AuroraListTile(title: Text(day.name), onTap: () => choose(day)),
///   ],
/// )
/// ```
///
/// {@category Containers}
class AuroraListGroup extends StatelessWidget {
  /// A panel with [children] on it.
  const AuroraListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.divided = false,
    this.style,
  });

  /// The rows, from the top.
  final List<Widget> children;

  /// The group's name, over the panel.
  final Widget? header;

  /// A note under the panel.
  final Widget? footer;

  /// Whether a hairline stands between two rows. Rows that are pressed show a
  /// face of their own and need none.
  final bool divided;

  /// Its look over [AuroraThemeData.listGroupStyle]: the panel, the corner and the padding round the rows.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).listGroupStyle,
    ], const {});
    final head = header;
    final foot = footer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null)
          AuroraSectionHeader(
            title: head,
            // On the rows' own words.
            style: const AuroraStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              ),
            ),
          ),
        AuroraPanel(part: part, children: _rows()),
        if (foot != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Semantics(
              container: true,
              child: DefaultTextStyle(
                style: part.theme.textTheme.secondary,
                child: foot,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _rows() => [
    for (final (i, row) in children.indexed) ...[
      if (divided && i > 0) const AuroraPanelRule(),
      row,
    ],
  ];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('divided', value: divided, ifTrue: 'divided'))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The panel rows stand on: a card's grey, with less room round it. Not
/// exported.
class AuroraPanel extends StatelessWidget {
  /// [part]'s panel under [children].
  const AuroraPanel({super.key, required this.part, required this.children});

  /// The part it belongs to.
  final AuroraPart part;

  /// The rows on it.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AuroraSurface(
    effects: part.effects,
    face: part.face(
      AuroraFace(fill: part.colors.panel, hairline: 0, radius: 20, reach: 0),
    ),
    child: Padding(
      padding: part.padding(const EdgeInsets.all(10)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

/// The hairline between two rows of a panel, clear of the faces they show.
/// Not exported.
class AuroraPanelRule extends StatelessWidget {
  /// A line as long as the rows' words.
  const AuroraPanelRule({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 3),
    child: AuroraDivider(indent: 10),
  );
}
