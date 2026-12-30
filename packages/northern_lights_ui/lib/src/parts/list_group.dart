import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';
import 'section_header.dart';

/// Rows on one panel, with a title above and a note below.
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
  /// A panel with [children].
  const AuroraListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.divided = false,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// The title above the panel.
  final Widget? header;

  /// The note below the panel.
  final Widget? footer;

  /// Whether there are lines between the rows. Rows that can be pressed don't
  /// need them.
  final bool divided;

  /// Its style, over [AuroraThemeData.listGroupStyle]: the panel, the corners
  /// and the space around the rows.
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

/// The panel below the rows of a list.
class AuroraPanel extends StatelessWidget {
  /// The panel of [part] with [children].
  const AuroraPanel({super.key, required this.part, required this.children});

  /// The component it belongs to.
  final AuroraPart part;

  /// The rows.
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

/// The line between two rows of a panel.
class AuroraPanelRule extends StatelessWidget {
  /// A line as long as the text of the rows.
  const AuroraPanelRule({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 3),
    child: AuroraDivider(indent: 10),
  );
}
