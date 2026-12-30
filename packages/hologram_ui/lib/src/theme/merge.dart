// How a part relates to the piece of light it is built in: building with it as its route materialises it, as the
// look draws it, or standing built on its own. Hologram builds two parts with their route: a dialog's panel and the
// command palette's window rise from their emitter as the route opens (HologramMaterialize). An app can choose
// otherwise, per part or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Whether a component appears together with the route that opens it, or is there at once.
///
/// This is for a [HologramDialog] and a [HologramCommandPalette], which appear from the bottom up as their route opens
/// ([HologramMaterialize]). Set it with a [HologramMergeScope] round one or several of them, or in the theme for a kind
/// of component ([HologramThemeData.merges]). The scope comes first; without either they appear with the route.
///
/// ```dart
/// showHologramDialog<void>(
///   context: context,
///   builder: (context) => HologramMergeScope(
///     merge: HologramMerge.separate,
///     child: HologramDialog(title: const Text('Saved')),
///   ),
/// )
/// ```
///
/// {@category Material}
enum HologramMerge {
  /// Appears with its route, from the bottom up.
  merge,

  /// Is there as a whole from the first frame.
  separate;

  /// What applies to a component of the type [kind]: [own] when given, else that of the nearest [HologramMergeScope],
  /// else the theme's ([HologramThemeData.merges]).
  ///
  /// The component rebuilds when the scope or the theme changes.
  static HologramMerge resolve(
    BuildContext context, {
    HologramMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<HologramMergeScope>();
    return scope?.merge ?? HologramTheme.of(context).merges.of(kind);
  }
}

/// The theme's choice of [HologramMerge]: [fallback] for all components, and [byKind] for those that differ,
/// [HologramDialog] and [HologramCommandPalette].
///
/// ```dart
/// HologramThemeData.dark().copyWith(
///   merges: const HologramMerges(byKind: {HologramDialog: HologramMerge.separate}),
/// )
/// ```
///
/// {@category Material}
@immutable
class HologramMerges with Diagnosticable {
  /// [fallback] for all, with [byKind] for those that differ.
  const HologramMerges({
    this.fallback = HologramMerge.merge,
    this.byKind = const {},
  });

  /// For all types that aren't in [byKind].
  final HologramMerge fallback;

  /// For each of these widget types.
  final Map<Type, HologramMerge> byKind;

  /// What applies to [kind]: its entry in [byKind], else [fallback].
  HologramMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// A copy with the given values replaced.
  HologramMerges copyWith({
    HologramMerge? fallback,
    Map<Type, HologramMerge>? byKind,
  }) => HologramMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is HologramMerges &&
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
        EnumProperty<HologramMerge>(
          'fallback',
          fallback,
          defaultValue: HologramMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, HologramMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, HologramMerge>{},
        ),
      );
  }
}

/// Sets [HologramMerge] for everything in [child], instead of the theme's ([HologramThemeData.merges]).
///
/// ```dart
/// HologramMergeScope(
///   merge: HologramMerge.separate,
///   child: HologramDialog(title: const Text('Saved')),
/// )
/// ```
///
/// {@category Material}
class HologramMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const HologramMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// Whether the components below appear with their route.
  final HologramMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      HologramMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(HologramMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<HologramMerge>('merge', merge));
  }
}
