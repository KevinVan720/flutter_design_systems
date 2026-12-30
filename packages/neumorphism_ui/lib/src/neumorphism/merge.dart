// How a surface relates to the surface it stands in: moulded from it, as the look draws it, or moulded on its own. The
// nesting table (NeumorphicSurface.resolve) is the look's: a part on a part is a step, a well in a well its floor, a
// slab in a slab a part. An app can choose otherwise, per surface, per subtree and per level in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'frames.dart';
import 'theme.dart';

/// How a surface is drawn on another one, such as a button on a card: as one piece with it, or as on the page. The
/// surface's own setting comes first, then that of the nearest [NeumorphicMergeScope], then the theme's,
/// [NeumorphicThemeData.merges].
///
/// ```dart
/// NeumorphicWell(
///   child: NeumorphicWell(
///     merge: NeumorphicMerge.separate,
///     child: Text('A well inside a well'),
///   ),
/// )
/// ```
enum NeumorphicMerge {
  /// As one piece with the surface round it: it is raised or pressed in only a little. The default.
  merge,

  /// As on the page: it is raised or pressed in as far as without a surface round it.
  separate;

  /// What counts for a surface of [level] at [context]: [own], or else that of the nearest [NeumorphicMergeScope], or
  /// else the theme's.
  static NeumorphicMerge resolve(
    BuildContext context, {
    NeumorphicMerge? own,
    NeumorphicSurfaceLevel? level,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<NeumorphicMergeScope>();
    return scope?.merge ?? NeumorphicTheme.of(context).merges.of(level);
  }
}

/// How the surfaces of a theme are drawn on each other.
///
/// ```dart
/// NeumorphicThemeData.porcelain().copyWith(
///   merges: const NeumorphicMerges(
///     byLevel: {NeumorphicSurfaceLevel.well: NeumorphicMerge.separate},
///   ),
/// )
/// ```
@immutable
class NeumorphicMerges with Diagnosticable {
  /// [fallback] for all surfaces, except for those in [byLevel].
  const NeumorphicMerges({
    this.fallback = NeumorphicMerge.merge,
    this.byLevel = const {},
  });

  /// What counts for a surface that isn't in [byLevel].
  final NeumorphicMerge fallback;

  /// What counts for the surfaces of each level.
  final Map<NeumorphicSurfaceLevel, NeumorphicMerge> byLevel;

  /// What counts for a surface of [level].
  NeumorphicMerge of(NeumorphicSurfaceLevel? level) =>
      byLevel[level] ?? fallback;

  /// A copy with the given values replaced.
  NeumorphicMerges copyWith({
    NeumorphicMerge? fallback,
    Map<NeumorphicSurfaceLevel, NeumorphicMerge>? byLevel,
  }) => NeumorphicMerges(
    fallback: fallback ?? this.fallback,
    byLevel: byLevel ?? this.byLevel,
  );

  @override
  bool operator ==(Object other) =>
      other is NeumorphicMerges &&
      other.fallback == fallback &&
      mapEquals(other.byLevel, byLevel);

  @override
  int get hashCode => Object.hash(
    fallback,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in byLevel.entries)
        Object.hash(key, value),
    ]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<NeumorphicMerge>(
          'fallback',
          fallback,
          defaultValue: NeumorphicMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<NeumorphicSurfaceLevel, NeumorphicMerge>>(
          'byLevel',
          byLevel,
          defaultValue: const <NeumorphicSurfaceLevel, NeumorphicMerge>{},
        ),
      );
  }
}

/// Sets how the surfaces inside it are drawn on each other, unless they have a setting of their own. It also counts for
/// dialogs, sheets and menus that open from inside it.
///
/// ```dart
/// NeumorphicMergeScope(
///   merge: NeumorphicMerge.separate,
///   child: NeumorphicCard(
///     children: [NeumorphicButton(onPressed: () {}, child: Text('Open'))],
///   ),
/// )
/// ```
class NeumorphicMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const NeumorphicMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// What counts for the surfaces inside it.
  final NeumorphicMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      NeumorphicMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(NeumorphicMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<NeumorphicMerge>('merge', merge));
  }
}
