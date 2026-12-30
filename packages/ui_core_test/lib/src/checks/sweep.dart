part of '../checks.dart';

/// Runs a check on several variants of a screen, such as dark mode, larger text
/// or right to left, and puts what it finds in one report.
///
/// ```dart
/// final report = await DesignSweep<double>(
///   variants: const {'text scale 1': 1, 'text scale 2': 2},
///   show: (scale) async {
///     await tester.pumpWidget(
///       MediaQuery(
///         data: MediaQueryData(textScaler: TextScaler.linear(scale)),
///         child: const SettingsScreen(),
///       ),
///     );
///     await tester.pumpAndSettle();
///   },
/// ).run(
///   () => const DesignOverflowCheck(
///     label: 'Mine',
///   ).check(tester.element(find.byType(SettingsScreen))),
/// );
/// report.verify();
/// ```
@immutable
class DesignSweep<V> {
  /// Creates a sweep over [variants].
  const DesignSweep({required this.variants, required this.show});

  /// The variants by name. Each line of the report starts with the name.
  final Map<String, V> variants;

  /// Shows the screen in `variant` and pumps it.
  final Future<void> Function(V variant) show;

  /// Shows each variant and runs [check] on it. There must be at least one
  /// variant.
  Future<DesignReport> run(FutureOr<DesignReport> Function() check) async {
    assert(variants.isNotEmpty, 'a sweep needs at least one variant');
    var label = '';
    final problems = <String>[];
    final advisories = <String>[];
    for (final MapEntry(key: name, value: variant) in variants.entries) {
      await show(variant);
      final report = await check();
      label = report.label;
      problems.addAll([for (final line in report.problems) '$name: $line']);
      advisories.addAll([for (final line in report.advisories) '$name: $line']);
    }
    return DesignReport(label, problems, advisories: advisories);
  }
}
