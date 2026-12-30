// How a part relates to the surface it stands on: set into its enamel in a seat, as the look draws it on a card, a
// dialog or a bar, or in a bezel of its own as on the page. An app can choose otherwise, per part or subtree with a
// scope, and per kind of part in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// How a component stands on a card, a dialog or a bar: in a recess cut into it, or in a chrome ring of its own as on
/// the page.
///
/// Set it for everything below with a [StreamlineMergeScope], or for every component of a kind in the theme
/// ([StreamlineThemeData.merges]). The nearest scope wins over the theme. The default is [merge].
///
/// ```dart
/// StreamlineCard(
///   child: StreamlineMergeScope(
///     merge: StreamlineMerge.separate,
///     child: StreamlineButton(onPressed: () {}, child: const Text('Bezelled')),
///   ),
/// )
/// ```
///
/// {@category Theme}
enum StreamlineMerge {
  /// In a recess cut into the surface.
  merge,

  /// In a chrome ring of its own, as on the page.
  separate;

  /// What holds for a component of [kind] at [context]: [own] when given, else the nearest [StreamlineMergeScope]'s,
  /// else the theme's for [kind].
  ///
  /// The component builds again when the scope or the theme changes.
  static StreamlineMerge resolve(
    BuildContext context, {
    StreamlineMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<StreamlineMergeScope>();
    return scope?.merge ?? StreamlineTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for how components stand on a card, a dialog or a bar: [fallback] for all, and [byKind] for
/// those that differ, by their widget type.
///
/// ```dart
/// StreamlineThemeData.light().copyWith(
///   merges: const StreamlineMerges(
///     byKind: {StreamlineButton: StreamlineMerge.separate},
///   ),
/// )
/// ```
///
/// {@category Theme}
@immutable
class StreamlineMerges with Diagnosticable {
  /// [fallback] for every component, except for the kinds in [byKind].
  const StreamlineMerges({
    this.fallback = StreamlineMerge.merge,
    this.byKind = const {},
  });

  /// The default for a component whose kind isn't in [byKind].
  final StreamlineMerge fallback;

  /// The default for each of these widget types.
  final Map<Type, StreamlineMerge> byKind;

  /// The default for a component of [kind]: its entry in [byKind], else [fallback].
  StreamlineMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// A copy with the given values replaced.
  StreamlineMerges copyWith({
    StreamlineMerge? fallback,
    Map<Type, StreamlineMerge>? byKind,
  }) => StreamlineMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is StreamlineMerges &&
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
        EnumProperty<StreamlineMerge>(
          'fallback',
          fallback,
          defaultValue: StreamlineMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, StreamlineMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, StreamlineMerge>{},
        ),
      );
  }
}

/// Sets for everything below how it stands on a card, a dialog or a bar. It wins over the theme's default
/// ([StreamlineThemeData.merges]).
///
/// ```dart
/// StreamlineMergeScope(
///   merge: StreamlineMerge.separate,
///   child: StreamlineCard(
///     child: StreamlineSlider(value: volume, onChanged: (v) => setState(() => volume = v)),
///   ),
/// )
/// ```
///
/// {@category Theme}
class StreamlineMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const StreamlineMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the components below stand on a card, a dialog or a bar.
  final StreamlineMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      StreamlineMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(StreamlineMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<StreamlineMerge>('merge', merge));
  }
}
