// How a part relates to what it stands on: moulded from its host, as the look draws it, or standing as on the housing.
// Appliance moulds a part from its host in two ways: a key on a panel sits in a recess moulded into it, and a fill in a
// group (a list group's row, a menu plate's row, a toolbar's key) keeps its corners concentric with the group's. An app
// can choose otherwise, per surface, per part or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Whether a component fits itself to what it stands on, which all do by default: a button on a panel stands in a
/// recess without a shadow, and the corners of a row or a button follow those of its group.
///
/// Set it on an [ApplianceSurface], for all in an [ApplianceMergeScope], or by the kind of component in
/// [ApplianceThemeData.merges]. The nearest one counts.
///
/// ```dart
/// AppliancePanel(
///   child: ApplianceMergeScope(
///     merge: ApplianceMerge.separate,
///     child: ApplianceButton(onPressed: () {}, child: const Text('Proud')),
///   ),
/// )
/// ```
enum ApplianceMerge {
  /// It fits itself to what it stands on.
  merge,

  /// It looks as on the page's background: a button on a panel has its shadow, and a row or a button in a group keeps
  /// its own corners.
  separate;

  /// The value for a component of [kind]: [own], or that of the nearest [ApplianceMergeScope], or that of the theme.
  ///
  /// [context] builds again when the scope or the theme changes.
  static ApplianceMerge resolve(
    BuildContext context, {
    ApplianceMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<ApplianceMergeScope>();
    return scope?.merge ?? ApplianceTheme.of(context).merges.of(kind);
  }
}

/// Which components fit themselves to what they stand on, for [ApplianceThemeData.merges].
///
/// These kinds can be in [byKind]: [ApplianceSurface] for buttons on a panel, and [ApplianceListTile],
/// [ApplianceMenuRow], [ApplianceButton] and [ApplianceIconButton] for those in a group.
///
/// ```dart
/// ApplianceThemeData.light().copyWith(
///   merges: const ApplianceMerges(byKind: {ApplianceSurface: ApplianceMerge.separate}),
/// )
/// ```
@immutable
class ApplianceMerges with Diagnosticable {
  /// [fallback] for all, except for the kinds in [byKind].
  const ApplianceMerges({
    this.fallback = ApplianceMerge.merge,
    this.byKind = const {},
  });

  /// The value for the kinds that aren't in [byKind].
  final ApplianceMerge fallback;

  /// The value for each kind, by the type of the widget.
  final Map<Type, ApplianceMerge> byKind;

  /// The value for [kind].
  ApplianceMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// A copy with the given values replaced.
  ApplianceMerges copyWith({
    ApplianceMerge? fallback,
    Map<Type, ApplianceMerge>? byKind,
  }) => ApplianceMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is ApplianceMerges &&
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
        EnumProperty<ApplianceMerge>(
          'fallback',
          fallback,
          defaultValue: ApplianceMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, ApplianceMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, ApplianceMerge>{},
        ),
      );
  }
}

/// Sets for all components in [child] whether they fit themselves to what they stand on. It comes before
/// [ApplianceThemeData.merges].
///
/// ```dart
/// ApplianceMergeScope(
///   merge: ApplianceMerge.separate,
///   child: AppliancePanel(child: ApplianceButton(onPressed: () {}, child: const Text('Proud'))),
/// )
/// ```
class ApplianceMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const ApplianceMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// Whether the components fit themselves.
  final ApplianceMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ApplianceMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(ApplianceMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<ApplianceMerge>('merge', merge));
  }
}
