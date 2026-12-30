// How a part relates to the frame it stands in: stepping its own ornament and outline down for the frame's, as the
// look draws it, or wearing them whole as on the page. Lacquer's parts step down in three places: a button inside a
// frame keeps its filet and leaves the corner hardware to the frame, a card inside a frame takes one string, and a row
// inside a group's outline draws none of its own. An app can choose otherwise, per part or subtree with a scope, and
// per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Whether a component fits itself to the card or the list it is in. All do by
/// default.
///
/// It is for three components: in a frame a [LacquerButton] has less trim and a
/// [LacquerCard] only one line, and in a group a [LacquerListTile] has no
/// outline of its own.
///
/// Set it with a [LacquerMergeScope], or for the whole app with
/// [LacquerThemeData.merges].
///
/// ```dart
/// LacquerCard(
///   child: LacquerMergeScope(
///     merge: LacquerMerge.separate,
///     child: LacquerButton(onPressed: () {}, child: const Text('Whole ornament')),
///   ),
/// )
/// ```
enum LacquerMerge {
  /// It has less decoration in a frame, and no outline of its own in a group.
  merge,

  /// It looks as on the page, whatever it is in.
  separate;

  /// The value for a component of [kind]: [own], or else that of the nearest
  /// [LacquerMergeScope], or else the theme's.
  static LacquerMerge resolve(
    BuildContext context, {
    LacquerMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<LacquerMergeScope>();
    return scope?.merge ?? LacquerTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for whether components fit themselves to what they are
/// in: [fallback] for all, and [byKind] for those that differ.
///
/// ```dart
/// LacquerThemeData.light().copyWith(
///   merges: const LacquerMerges(byKind: {LacquerButton: LacquerMerge.separate}),
/// )
/// ```
@immutable
class LacquerMerges with Diagnosticable {
  /// [fallback] for all, except for the kinds in [byKind].
  const LacquerMerges({
    this.fallback = LacquerMerge.merge,
    this.byKind = const {},
  });

  /// The value for the kinds that aren't in [byKind].
  final LacquerMerge fallback;

  /// The value for each kind, by the type of the widget.
  final Map<Type, LacquerMerge> byKind;

  /// The value for [kind].
  LacquerMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// A copy with the given values replaced.
  LacquerMerges copyWith({
    LacquerMerge? fallback,
    Map<Type, LacquerMerge>? byKind,
  }) => LacquerMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is LacquerMerges &&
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
        EnumProperty<LacquerMerge>(
          'fallback',
          fallback,
          defaultValue: LacquerMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, LacquerMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, LacquerMerge>{},
        ),
      );
  }
}

/// Sets whether the components in it fit themselves to the card or the list
/// they are in.
///
/// ```dart
/// LacquerMergeScope(
///   merge: LacquerMerge.separate,
///   child: LacquerCard(child: Text('A card that keeps its own frame')),
/// )
/// ```
class LacquerMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const LacquerMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// Whether they fit themselves.
  final LacquerMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      LacquerMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(LacquerMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<LacquerMerge>('merge', merge));
  }
}
