import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import '../face/face.dart';
import '../face/ground.dart';
import '../face/outline.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';
import 'list_tile.dart';
import 'section_header.dart';

/// Rows that belong together, on one card, with a name over it and a note
/// under it.
///
/// No line stands between them: their height keeps them apart.
///
/// ```dart
/// HyperListGroup(
///   header: const Text('Reminders'),
///   footer: const Text('Sent at nine in the morning.'),
///   children: [
///     for (final day in days)
///       HyperListTile(title: Text(day.name), onTap: () => choose(day)),
///   ],
/// )
/// ```
///
/// {@category Containers}
class HyperListGroup extends StatelessWidget {
  /// A card with [children] on it.
  const HyperListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.divided = false,
    this.style,
  });

  /// The rows, from the top.
  final List<Widget> children;

  /// The group's name, over the card.
  final Widget? header;

  /// A note under the card.
  final Widget? footer;

  /// Whether a hairline stands between two rows, for rows that are not of one
  /// height.
  final bool divided;

  /// Its look over [HyperThemeData.listGroupStyle]: the card, the corner and
  /// the padding round the rows.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).listGroupStyle,
    ], const {});
    final head = header;
    final foot = footer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null)
          HyperSectionHeader(
            title: head,
            // On the rows' own words.
            style: const HyperStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.fromLTRB(16, 8, 16, 8),
              ),
            ),
          ),
        HyperPanel(part: part, children: _rows()),
        if (foot != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
      if (divided && i > 0) const HyperPanelRule(),
      HyperRowPlace(
        corners: children.length == 1
            ? HyperRoundedCorners.all
            : i == 0
            ? HyperRoundedCorners.top
            : i == children.length - 1
            ? HyperRoundedCorners.bottom
            : HyperRoundedCorners.none,
        child: row,
      ),
    ],
  ];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('divided', value: divided, ifTrue: 'divided'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A [HyperListGroup] for a long list: a sliver that builds only the rows in
/// view.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const HyperSliverAppBar(title: Text('Tasks')),
///     HyperSliverListGroup(
///       itemCount: tasks.length,
///       itemBuilder: (context, index) =>
///           HyperListTile(title: Text(tasks[index].title)),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class HyperSliverListGroup extends StatelessWidget {
  /// A card with [itemCount] rows on it.
  const HyperSliverListGroup({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.findChildIndexCallback,
    this.style,
  });

  /// How many rows there are.
  final int itemCount;

  /// Builds one row.
  final IndexedWidgetBuilder itemBuilder;

  /// Where the row with a key is now, so that it keeps its state when the rows
  /// change places: the key of what [itemBuilder] builds.
  final ChildIndexGetter? findChildIndexCallback;

  /// Its look over [HyperThemeData.listGroupStyle]: the card and the corner.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).listGroupStyle,
    ], const {});
    final face = part.face(HyperFace(fill: part.ground.cardColor(part.colors)));
    return DecoratedSliver(
      decoration: RawBoxDecoration(
        color: face.fill,
        borderRadius: BorderRadius.circular(face.radius),
        border: switch ((face.rim, face.edge)) {
          (final rim?, _) => Border.fromBorderSide(rim),
          (_, final edge?) when face.edgeWidth > 0 => Border.all(
            color: edge,
            width: face.edgeWidth,
          ),
          _ => null,
        },
        boxShadow: face.shadows,
      ),
      sliver: SliverList.builder(
        itemCount: itemCount,
        findChildIndexCallback: findChildIndexCallback,
        itemBuilder: (context, index) {
          final row = itemBuilder(context, index);
          return HyperRowPlace(
            key: row.key,
            corners: itemCount == 1
                ? HyperRoundedCorners.all
                : index == 0
                ? HyperRoundedCorners.top
                : index == itemCount - 1
                ? HyperRoundedCorners.bottom
                : HyperRoundedCorners.none,
            child: HyperGround(kind: HyperGroundKind.card, child: row),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The card rows stand on. Not exported.
class HyperPanel extends StatelessWidget {
  /// [part]'s card under [children].
  const HyperPanel({super.key, required this.part, required this.children});

  /// The part it belongs to.
  final HyperPart part;

  /// The rows on it.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => HyperGround(
    kind: HyperGroundKind.card,
    child: part.surface(
      HyperFace(
        fill: part.ground.cardColor(part.colors),
        material: HyperMaterial.card,
      ),
      child: Padding(
        padding: part.padding(EdgeInsets.zero),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

/// The hairline between two rows of a card, as long as their words. Not
/// exported.
class HyperPanelRule extends StatelessWidget {
  /// A line as long as the rows' words.
  const HyperPanelRule({super.key});

  @override
  Widget build(BuildContext context) => const HyperDivider(indent: 16);
}
