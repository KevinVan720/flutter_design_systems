/// The fonts of Retro Desktop, which come with the package.
library;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

// The package that bundles Retro Desktop's faces, or null when the app does.
// The typeface resolves bundled families to Flutter's package-qualified font names; app fonts remain unqualified.
// ignore: unnecessary_nullable_for_final_variable_declarations — nullable by design: null where an app bundles the faces itself.
const String? _retroDesktopFontPackage = 'retro_desktop_ui';

/// The full name of a font of this package, for a `TextStyle` of your own.
///
/// ```dart
/// final loader = FontLoader(retroDesktopFontFamily('AtkinsonNext'))..addFont(bytes); await loader.load();
/// ```
String retroDesktopFontFamily(String family) =>
    _retroDesktopFontPackage == null || !_faces.containsKey(family)
    ? family
    : 'packages/$_retroDesktopFontPackage/$family';

/// The files of each font.
const Map<String, List<String>> _faces = {
  'Jersey15': ['Jersey15-OneFace'],
  'AtkinsonNext': [
    'AtkinsonNext-400',
    'AtkinsonNext-400Italic',
    'AtkinsonNext-600',
    'AtkinsonNext-700',
  ],
  'AtkinsonMono': ['AtkinsonMono-400', 'AtkinsonMono-600', 'AtkinsonMono-700'],
};

/// Loads the fonts of Retro Desktop and its icons in a widget test.
///
/// An app has them by itself. A font that can't be loaded is reported, and the test goes on.
///
/// ```dart
/// setUpAll(retroDesktopLoadFonts);
/// ```
Future<void> retroDesktopLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    retroDesktopFontFamily(family): [
      for (final file in files)
        _retroDesktopFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$_retroDesktopFontPackage/assets/fonts/$file.ttf',
    ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});

/// The fonts of a theme: one for titles and controls, one for text, and one for numbers that line up.
///
/// Set your own to use a brand's, or for a language these don't have. Give each its `capHeight`, so that labels are in
/// the middle of their buttons.
///
/// ```dart
/// RetroDesktopTypeface(body: RawTypeface(family: 'Inter', capHeight: .728))
/// ```
@immutable
class RetroDesktopTypeface with Diagnosticable {
  /// The fonts of Retro Desktop, except for those you give.
  const RetroDesktopTypeface({
    this.chrome = jersey15,
    this.body = atkinsonNext,
    this.mono = atkinsonMono,
    this.fallback = const [],
  });

  /// Jersey 15, a font made of pixels.
  static const RawTypeface jersey15 = RawTypeface(
    family: 'Jersey15',
    package: _retroDesktopFontPackage,
    capHeight: 750 / 1350,
  );

  /// Atkinson Hyperlegible Next.
  static const RawTypeface atkinsonNext = RawTypeface(
    family: 'AtkinsonNext',
    package: _retroDesktopFontPackage,
    capHeight: .668,
  );

  /// Atkinson Hyperlegible Mono.
  static const RawTypeface atkinsonMono = RawTypeface(
    family: 'AtkinsonMono',
    package: _retroDesktopFontPackage,
    capHeight: .668,
  );

  /// The font of titles, buttons, tabs and menus.
  final RawTypeface chrome;

  /// The font of text.
  final RawTypeface body;

  /// The font of numbers that line up, and of code.
  final RawTypeface mono;

  /// The fonts for letters that the others don't have, such as Japanese ones.
  ///
  /// Name a font that your app loads later here too: on the web it is used only where a style names it.
  final List<String> fallback;

  /// All three.
  List<RawTypeface> get typefaces => [chrome, body, mono];

  /// A copy with the given values replaced.
  RetroDesktopTypeface copyWith({
    RawTypeface? chrome,
    RawTypeface? body,
    RawTypeface? mono,
    List<String>? fallback,
  }) => RetroDesktopTypeface(
    chrome: chrome ?? this.chrome,
    body: body ?? this.body,
    mono: mono ?? this.mono,
    fallback: fallback ?? this.fallback,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopTypeface &&
      chrome == other.chrome &&
      body == other.body &&
      mono == other.mono &&
      listEquals(fallback, other.fallback);

  @override
  int get hashCode => Object.hash(chrome, body, mono, Object.hashAll(fallback));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'chrome',
          chrome,
          defaultValue: jersey15,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'body',
          body,
          defaultValue: atkinsonNext,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'mono',
          mono,
          defaultValue: atkinsonMono,
        ),
      )
      ..add(
        IterableProperty<String>(
          'fallback',
          fallback,
          defaultValue: const <String>[],
        ),
      );
  }
}
