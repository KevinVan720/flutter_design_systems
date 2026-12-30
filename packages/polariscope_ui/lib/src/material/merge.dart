import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Whether a component continues the bands of what it is on, such as a card or
/// a dialog, or has its own.
///
/// Set it for the widgets below a [PolariscopeMergeScope], or for a kind of
/// component in [PolariscopeThemeData.merges].
///
/// A component whose style has bands always has its own.
///
/// ```dart
/// PolariscopeCard(
///   child: PolariscopeMergeScope(
///     merge: PolariscopeMerge.separate,
///     child: PolariscopeButton(onPressed: () {}, child: const Text('Open')),
///   ),
/// )
/// ```
///
/// {@category Theme}
enum PolariscopeMerge {
  /// It continues the bands of the piece that it is on.
  merge,

  /// It has bands of its own, as a piece laid on another.
  separate,
}

/// Whether a component of [kind] at [context] continues the bands of what it is
/// on: what the nearest [PolariscopeMergeScope] says, else what the theme says.
PolariscopeMerge mergeOf(BuildContext context, Object? kind) =>
    context
        .dependOnInheritedWidgetOfExactType<PolariscopeMergeScope>()
        ?.merge ??
    PolariscopeTheme.of(context).merges.of(kind);

/// Whether each kind of component continues the bands of what it is on:
/// [fallback] for all kinds, and [byKind] for those that differ.
///
/// The kind is the type of the widget, such as `PolariscopeCard`.
///
/// ```dart
/// PolariscopeThemeData.light().copyWith(
///   merges: const PolariscopeMerges(
///     byKind: {PolariscopeCard: PolariscopeMerge.separate},
///   ),
/// )
/// ```
///
/// {@category Theme}
@immutable
class PolariscopeMerges with Diagnosticable {
  /// [fallback] for all, except for the kinds in [byKind].
  const PolariscopeMerges({
    this.fallback = PolariscopeMerge.merge,
    this.byKind = const {},
  });

  /// The value for the kinds that aren't in [byKind].
  final PolariscopeMerge fallback;

  /// The value for each kind, by the type of the widget.
  final Map<Object, PolariscopeMerge> byKind;

  /// The value for [kind].
  PolariscopeMerge of(Object? kind) => byKind[kind] ?? fallback;

  /// A copy with the given values replaced.
  PolariscopeMerges copyWith({
    PolariscopeMerge? fallback,
    Map<Object, PolariscopeMerge>? byKind,
  }) => PolariscopeMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeMerges &&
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
    properties.add(EnumProperty<PolariscopeMerge>('fallback', fallback));
    properties.add(
      DiagnosticsProperty<Map<Object, PolariscopeMerge>>(
        'byKind',
        byKind,
        defaultValue: const <Object, PolariscopeMerge>{},
      ),
    );
  }
}

/// Sets whether the components in [child] continue the bands of what they are
/// on.
///
/// It comes before [PolariscopeThemeData.merges]. It doesn't reach dialogs,
/// sheets and menus, which open above the page: put a scope into them, or set
/// the theme.
///
/// ```dart
/// PolariscopeMergeScope(
///   merge: PolariscopeMerge.separate,
///   child: PolariscopeCard(
///     child: PolariscopeButton(onPressed: () {}, child: const Text('Open')),
///   ),
/// )
/// ```
///
/// {@category Theme}
class PolariscopeMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const PolariscopeMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// Whether they continue the bands.
  final PolariscopeMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      PolariscopeMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(PolariscopeMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<PolariscopeMerge>('merge', merge));
  }
}
