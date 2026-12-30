// How a part relates to the clay it stands on: keeping to it, as the look draws it, or standing as it does on the
// background. Clay's parts keep to a slab in three places: a row's plate and an open swipe row's actions keep
// concentric with a group's slab (ClaySlabCorner), and a disclosure in a ClayDisclosureGroup stands on the group's slab
// rather than one of its own. An app can choose otherwise, per part or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'collections.dart' show ClaySwipeRow;
import 'display.dart' show ClayDisclosure, ClayDisclosureGroup;
import 'lists.dart' show ClayGroup, ClayListTile;
import 'shared/corners.dart' show ClaySlabCorner;
import 'theme.dart';

/// How a component is drawn on a card, such as a row in a [ClayGroup]: with corners that fit those of the card, or as
/// on the page. The value of the nearest [ClayMergeScope] comes first, then that of the theme, [ClayThemeData.merges].
///
/// It counts for a [ClayListTile], a [ClaySwipeRow] and a [ClayDisclosure].
///
/// ```dart
/// ClayGroup(
///   children: [
///     ClayMergeScope(
///       merge: ClayMerge.separate,
///       child: ClayListTile(title: Text('Its own corners'), onTap: () {}),
///     ),
///   ],
/// )
/// ```
enum ClayMerge {
  /// As a part of the card: its corners fit those of the card, and a [ClayDisclosure] in a [ClayDisclosureGroup] has no
  /// card of its own. The default.
  merge,

  /// As on the page, with its own corners, and for a [ClayDisclosure] a card of its own.
  separate;

  /// What counts for a widget of the type [kind] at [context]: [own], or else that of the nearest [ClayMergeScope], or
  /// else the theme's. It only matters on a card; see [ClaySlabCorner].
  static ClayMerge resolve(BuildContext context, {ClayMerge? own, Type? kind}) {
    if (own != null) return own;
    final scope = context.dependOnInheritedWidgetOfExactType<ClayMergeScope>();
    return scope?.merge ?? ClayTheme.of(context).merges.of(kind);
  }
}

/// How the components of a theme are drawn on a card.
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(
///   merges: const ClayMerges(byKind: {ClayDisclosure: ClayMerge.separate}),
/// )
/// ```
@immutable
class ClayMerges with Diagnosticable {
  /// [fallback] for all components, except for those in [byKind].
  const ClayMerges({this.fallback = ClayMerge.merge, this.byKind = const {}});

  /// What counts for a component that isn't in [byKind].
  final ClayMerge fallback;

  /// What counts for a type of widget: [ClayListTile], [ClaySwipeRow] or [ClayDisclosure].
  final Map<Type, ClayMerge> byKind;

  /// What counts for a widget of the type [kind].
  ClayMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// A copy with the given values replaced.
  ClayMerges copyWith({ClayMerge? fallback, Map<Type, ClayMerge>? byKind}) =>
      ClayMerges(
        fallback: fallback ?? this.fallback,
        byKind: byKind ?? this.byKind,
      );

  @override
  bool operator ==(Object other) =>
      other is ClayMerges &&
      other.fallback == fallback &&
      mapEquals(other.byKind, byKind);

  @override
  int get hashCode => Object.hash(
    fallback,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in byKind.entries)
        Object.hash(key, value),
    ]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ClayMerge>(
          'fallback',
          fallback,
          defaultValue: ClayMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, ClayMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, ClayMerge>{},
        ),
      );
  }
}

/// Sets how the components inside it are drawn on a card.
///
/// ```dart
/// ClayDisclosureGroup(
///   children: [
///     ClayMergeScope(
///       merge: ClayMerge.separate,
///       child: ClayDisclosure(title: Text('On its own slab'), child: Text('…')),
///     ),
///   ],
/// )
/// ```
class ClayMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const ClayMergeScope({super.key, required this.merge, required super.child});

  /// What counts for the components inside it.
  final ClayMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ClayMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(ClayMergeScope oldWidget) => merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<ClayMerge>('merge', merge));
  }
}
