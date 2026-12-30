// How a part relates to what holds it: keeping to it as the look draws it, or standing as it does alone. Retro Desktop
// draws a window inside a window inactive, rows with their group's inner corners, and bare media meeting a card's
// corners. An app can choose otherwise, per part or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Whether a component adapts to what it is in: a [RetroDesktopWindow] in another window isn't active, a row takes the
/// corners of its group, and a picture those of its card.
///
/// They do by default. Change it for some with a [RetroDesktopMergeScope], or for the whole app with
/// [RetroDesktopThemeData.merges].
///
/// ```dart
/// RetroDesktopMergeScope(
///   merge: RetroDesktopMerge.separate,
///   child: RetroDesktopListTile(title: const Text('Square on its own')),
/// )
/// ```
///
/// {@category Theme}
enum RetroDesktopMerge {
  /// Adapts to what it is in.
  merge,

  /// Is drawn as it is alone.
  separate;

  /// What holds for a widget of the type [kind] at [context]: [own], else that of the nearest [RetroDesktopMergeScope],
  /// else the theme's.
  static RetroDesktopMerge resolve(
    BuildContext context, {
    RetroDesktopMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<RetroDesktopMergeScope>();
    return scope?.merge ?? RetroDesktopTheme.of(context).merges.of(kind);
  }
}

/// Which widgets of a theme adapt to what they are in.
///
/// ```dart
/// RetroDesktopThemeData.classic().copyWith(
///   merges: const RetroDesktopMerges(byKind: {RetroDesktopWindow: RetroDesktopMerge.separate}),
/// )
/// ```
/// {@category Theme}
@immutable
class RetroDesktopMerges with Diagnosticable {
  /// [fallback] for all, except for those in [byKind].
  const RetroDesktopMerges({
    this.fallback = RetroDesktopMerge.merge,
    this.byKind = const {},
  });

  /// What holds for a widget that isn't in [byKind].
  final RetroDesktopMerge fallback;

  /// What holds for a type of widget: [RetroDesktopWindow], [RetroDesktopListTile], [RetroDesktopTaskRow] or
  /// [RetroDesktopMedia].
  final Map<Type, RetroDesktopMerge> byKind;

  /// What holds for a widget of the type [kind].
  RetroDesktopMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// A copy with the given values replaced.
  RetroDesktopMerges copyWith({
    RetroDesktopMerge? fallback,
    Map<Type, RetroDesktopMerge>? byKind,
  }) => RetroDesktopMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopMerges &&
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
        EnumProperty<RetroDesktopMerge>(
          'fallback',
          fallback,
          defaultValue: RetroDesktopMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, RetroDesktopMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, RetroDesktopMerge>{},
        ),
      );
  }
}

/// Sets whether the widgets below it adapt to what they are in.
///
/// ```dart
/// RetroDesktopMergeScope(
///   merge: RetroDesktopMerge.separate,
///   child: RetroDesktopListTile(title: const Text('Square on its own')),
/// )
/// ```
/// {@category Theme}
class RetroDesktopMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const RetroDesktopMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// What holds for the widgets below.
  final RetroDesktopMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RetroDesktopMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(RetroDesktopMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<RetroDesktopMerge>('merge', merge));
  }
}
