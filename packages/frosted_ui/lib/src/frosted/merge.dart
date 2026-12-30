// How a part relates to the glass it stands on: raised a step on it as the look draws it, or standing as on the page,
// its glass reading what is behind it itself. Frosted's glass on glass is raised a step (FrostedGlass), and a lesser
// button on glass is shaded into it with no shadow of its own (FrostedButton). An app can choose otherwise, per part
// or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// How a component on glass relates to that glass.
///
/// Set it for one [FrostedGlass] ([FrostedGlass.merge]), for all widgets below a [FrostedMergeScope], or for a kind of
/// component in the theme ([FrostedThemeData.merges]). The nearest one counts.
///
/// It matters for a [FrostedGlass] and for a [FrostedButton].
///
/// ```dart
/// FrostedCard(
///   child: FrostedMergeScope(
///     merge: FrostedMerge.separate,
///     child: FrostedButton(onPressed: () {}, child: const Text('Share')),
///   ),
/// )
/// ```
///
/// {@category Theme}
enum FrostedMerge {
  /// One surface with the glass below it: a little lighter, without a blur or a shadow of its own. The default.
  merge,

  /// A surface of its own, as directly on the page, with its own blur and shadow.
  separate;

  /// How a component of this [kind] relates to the glass below it: [own] when given, or else that of the nearest
  /// [FrostedMergeScope], or else that of the theme.
  static FrostedMerge resolve(
    BuildContext context, {
    FrostedMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<FrostedMergeScope>();
    return scope?.merge ?? FrostedTheme.of(context).merges.of(kind);
  }
}

/// How components relate to the glass below them, for the whole app: [byKind] for some kinds, and [fallback] for all
/// others.
///
/// ```dart
/// FrostedThemeData.opal().copyWith(
///   merges: const FrostedMerges(byKind: {FrostedButton: FrostedMerge.separate}),
/// )
/// ```
///
/// {@category Theme}
@immutable
class FrostedMerges with Diagnosticable {
  /// A value for all components, and others for those [byKind].
  const FrostedMerges({
    this.fallback = FrostedMerge.merge,
    this.byKind = const {},
  });

  /// The value for the kinds that aren't in [byKind].
  final FrostedMerge fallback;

  /// The value for each kind, by its widget type: [FrostedGlass] or [FrostedButton].
  final Map<Type, FrostedMerge> byKind;

  /// The value for this [kind].
  FrostedMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// A copy with the given values.
  FrostedMerges copyWith({
    FrostedMerge? fallback,
    Map<Type, FrostedMerge>? byKind,
  }) => FrostedMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is FrostedMerges &&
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
        EnumProperty<FrostedMerge>(
          'fallback',
          fallback,
          defaultValue: FrostedMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, FrostedMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, FrostedMerge>{},
        ),
      );
  }
}

/// Sets how the components below it relate to the glass they are on, instead of [FrostedThemeData.merges].
///
/// ```dart
/// FrostedCard(
///   child: FrostedMergeScope(
///     merge: FrostedMerge.separate,
///     child: FrostedButton(onPressed: () {}, child: const Text('Share')),
///   ),
/// )
/// ```
///
/// {@category Theme}
class FrostedMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const FrostedMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the components below relate to the glass they are on.
  final FrostedMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      FrostedMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(FrostedMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<FrostedMerge>('merge', merge));
  }
}
