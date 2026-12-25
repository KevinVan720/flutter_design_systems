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
/// BacklitListGroup(
///   header: const Text('Reminders'),
///   footer: const Text('Sent at nine in the morning.'),
///   children: [
///     for (final day in days)
///       BacklitListTile(title: Text(day.name), onTap: () => choose(day)),
///   ],
/// )
/// ```
///
/// {@category Containers}
class BacklitListGroup extends StatelessWidget {
  /// A panel with [children] on it.
  const BacklitListGroup({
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

  /// Its look over [BacklitThemeData.listGroupStyle]: the panel, the corner and the padding round the rows.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).listGroupStyle,
    ], const {});
    final head = header;
    final foot = footer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null)
          BacklitSectionHeader(
            title: head,
            // On the rows' own words.
            style: const BacklitStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 26, vertical: 10),
              ),
            ),
          ),
        BacklitPanel(part: part, children: _rows()),
        if (foot != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 10, 26, 0),
            child: DefaultTextStyle(
              style: part.theme.textTheme.secondary,
              child: foot,
            ),
          ),
      ],
    );
  }

  List<Widget> _rows() => [
    for (final (i, row) in children.indexed) ...[
      if (divided && i > 0) const BacklitPanelRule(),
      row,
    ],
  ];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('divided', value: divided, ifTrue: 'divided'))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// The panel rows stand on: a card's grey, with less room round it. Not
/// exported.
class BacklitPanel extends StatelessWidget {
  /// [part]'s panel under [children].
  const BacklitPanel({super.key, required this.part, required this.children});

  /// The part it belongs to.
  final BacklitPart part;

  /// The rows on it.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => BacklitSurface(
    effects: part.effects,
    isWall: true,
    face: part.face(BacklitFace(fill: part.colors.panel, radius: 26, touch: 0)),
    child: Padding(
      padding: part.padding(const EdgeInsets.all(12)),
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
class BacklitPanelRule extends StatelessWidget {
  /// A line as long as the rows' words.
  const BacklitPanelRule({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 4),
    child: BacklitDivider(indent: 14),
  );
}
