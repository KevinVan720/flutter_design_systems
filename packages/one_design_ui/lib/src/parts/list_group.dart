import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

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
/// A line stands between two rows, from where their words begin; [OneFeel.lines]
/// takes it away.
///
/// ```dart
/// OneListGroup(
///   header: const Text('Reminders'),
///   footer: const Text('Sent at nine in the morning.'),
///   children: [
///     for (final day in days)
///       OneListTile(title: Text(day.name), onTap: () => choose(day)),
///   ],
/// )
/// ```
///
/// {@category Containers}
class OneListGroup extends StatelessWidget {
  /// A card with [children] on it.
  const OneListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.framed = true,
    this.style,
  });

  /// The rows, from the top.
  final List<Widget> children;

  /// The group's name, over the card.
  final Widget? header;

  /// A note under the card.
  final Widget? footer;

  /// Whether it brings its card; without one the rows stand on the page, as in
  /// the list beside an open page.
  final bool framed;

  /// Its look over [OneThemeData.listGroupStyle]: the card, the corner and
  /// the padding round the rows.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).listGroupStyle,
    ], const {});
    final head = header;
    final foot = footer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null) OneSectionHeader(title: head),
        if (framed)
          OnePanel(part: part, children: _rows(part.feel.lines!))
        else
          ..._rows(part.feel.lines!),
        if (foot != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 9, 18, 0),
            child: DefaultTextStyle(
              style: part.theme.textTheme.secondary.copyWith(
                fontSize: 13,
                height: 17.5 / 13,
              ),
              child: foot,
            ),
          ),
      ],
    );
  }

  // No line touches a chosen row that has a face of its own.
  bool _plain(int index) => switch (children[index]) {
    OneListTile(selected: true) => framed,
    _ => true,
  };

  List<Widget> _rows(bool lines) => [
    for (final (i, row) in children.indexed)
      OneRowPlace(
        corners: framed ? _corners(i, children.length) : OneCorners.all,
        ruled: lines && i > 0 && _plain(i) && _plain(i - 1),
        apart: !framed,
        child: row,
      ),
  ];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('framed', value: framed, ifFalse: 'without a card'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

OneCorners _corners(int index, int count) => count == 1
    ? OneCorners.all
    : index == 0
    ? OneCorners.top
    : index == count - 1
    ? OneCorners.bottom
    : OneCorners.none;

/// A [OneListGroup] for a long list: a sliver that builds only the rows in
/// view.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const OneSliverAppBar(title: Text('Tasks')),
///     OneSliverListGroup(
///       itemCount: tasks.length,
///       itemBuilder: (context, index) =>
///           OneListTile(title: Text(tasks[index].title)),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class OneSliverListGroup extends StatelessWidget {
  /// A card with [itemCount] rows on it.
  const OneSliverListGroup({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.findChildIndexCallback,
    this.framed = true,
    this.style,
  });

  /// How many rows there are.
  final int itemCount;

  /// Builds one row.
  final IndexedWidgetBuilder itemBuilder;

  /// Where the row with a key is now, so that it keeps its state when the rows
  /// change places: the key of what [itemBuilder] builds.
  final ChildIndexGetter? findChildIndexCallback;

  /// As [OneListGroup.framed].
  final bool framed;

  /// Its look over [OneThemeData.listGroupStyle]: the card and the corner.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).listGroupStyle,
    ], const {});
    final face = part.face(
      OneFace(
        fill: part.ground.cardColor(part.colors),
        smooth: OneFace.running,
      ),
    );
    final rows = SliverList.builder(
      itemCount: itemCount,
      findChildIndexCallback: findChildIndexCallback,
      itemBuilder: (context, index) {
        final row = itemBuilder(context, index);
        return OneRowPlace(
          key: row.key,
          corners: framed ? _corners(index, itemCount) : OneCorners.all,
          ruled: part.feel.lines! && index > 0,
          apart: !framed,
          child: framed ? OneGround(kind: OneGroundKind.card, child: row) : row,
        );
      },
    );
    if (!framed) return rows;
    return DecoratedSliver(
      decoration: OnePieceDecoration(
        color: face.fill,
        radius: face.radius,
        smooth: face.smooth,
      ),
      sliver: rows,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// The card rows stand on. Not exported.
class OnePanel extends StatelessWidget {
  /// [part]'s card under [children].
  const OnePanel({super.key, required this.part, required this.children});

  /// The part it belongs to.
  final OnePart part;

  /// The rows on it.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => OneGround(
    kind: OneGroundKind.card,
    child: part.surface(
      OneFace(
        fill: part.ground.cardColor(part.colors),
        smooth: OneFace.running,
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

/// The line between two rows of a card, as long as their words. Not exported.
class OnePanelRule extends StatelessWidget {
  /// A line as long as the rows' words.
  const OnePanelRule({super.key});

  @override
  Widget build(BuildContext context) => const OneDivider(indent: 24);
}
