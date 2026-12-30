import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/ground.dart';
import '../face/outline.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';
import 'list_tile.dart';
import 'section_header.dart';

/// Rows that belong together, on one card, with a title above and a note below.
/// [OneFeel.lines] decides whether there are lines between them. For a long
/// list in a [CustomScrollView], use a [OneSliverListGroup].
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
  /// A group of [children].
  const OneListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.framed = true,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// The title above the rows.
  final Widget? header;

  /// The note below the rows.
  final Widget? footer;

  /// Whether it has a card. Without one the rows are directly on the page, as
  /// in the list beside an open page.
  final bool framed;

  /// Its style, over [OneThemeData.listGroupStyle]: the card, the corners and
  /// the space around the rows.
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
                fontSize: 12.3,
                height: 16.5 / 12.3,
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
        corners: framed ? _corners(i, children.length) : OneRoundedCorners.all,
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

OneRoundedCorners _corners(int index, int count) => count == 1
    ? OneRoundedCorners.all
    : index == 0
    ? OneRoundedCorners.top
    : index == count - 1
    ? OneRoundedCorners.bottom
    : OneRoundedCorners.none;

/// A [OneListGroup] for a long list in a [CustomScrollView]. It builds only the
/// rows that can be seen.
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
  /// A group of [itemCount] rows.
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

  /// Builds the row at an index.
  final IndexedWidgetBuilder itemBuilder;

  /// The index of the row with a key, so that it keeps its state when the rows
  /// change places: the key of what [itemBuilder] builds.
  final ChildIndexGetter? findChildIndexCallback;

  /// As [OneListGroup.framed].
  final bool framed;

  /// Its style, over [OneThemeData.listGroupStyle]: the card and the corners.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).listGroupStyle,
    ], const {});
    final face = part.face(oneCardFace(part));
    final rows = SliverList.builder(
      itemCount: itemCount,
      findChildIndexCallback: findChildIndexCallback,
      itemBuilder: (context, index) {
        final row = itemBuilder(context, index);
        return OneRowPlace(
          key: row.key,
          corners: framed ? _corners(index, itemCount) : OneRoundedCorners.all,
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
        shadow: part.ground == OneGroundKind.glow ? part.feel.lift! : 0,
        isDark: part.colors.isDark,
        rim: face.rim,
        shadows: face.shadows,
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

/// The card below the rows of a group.
class OnePanel extends StatelessWidget {
  /// The card of [part] with [children].
  const OnePanel({super.key, required this.part, required this.children});

  /// The component it belongs to.
  final OnePart part;

  /// The rows.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => OneGround(
    kind: OneGroundKind.card,
    child: part.surface(
      oneCardFace(part),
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

/// The line between two rows of a group.
class OnePanelRule extends StatelessWidget {
  /// A line that ends 16 from the sides of the card.
  const OnePanelRule({super.key});

  @override
  Widget build(BuildContext context) => const OneDivider(indent: 16);
}
