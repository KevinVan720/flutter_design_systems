// A shortcut written out, as Fluent's menus and tooltips write one.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../../styled.dart';

/// A keyboard shortcut as text, such as "Ctrl+K", for a menu or a tooltip.
///
/// ```dart
/// Fluent2Kbd(const ['Ctrl', 'K'])
/// ```
class Fluent2Kbd extends StatelessWidget {
  /// The [keys], in the order they are pressed.
  const Fluent2Kbd(this.keys, {this.style, super.key}) : shortcut = null;

  /// The keys of [shortcut], written as the platform does: "Ctrl+Shift+N", or "⇧ ⌘ N" on macOS and iOS.
  ///
  /// ```dart
  /// Fluent2Kbd.shortcut(const SingleActivator(LogicalKeyboardKey.keyK, control: true))
  /// ```
  const Fluent2Kbd.shortcut(
    MenuSerializableShortcut this.shortcut, {
    this.style,
    super.key,
  }) : keys = const [];

  /// The names of the keys; empty with [Fluent2Kbd.shortcut].
  final List<String> keys;

  /// The shortcut to write; null with the plain constructor.
  final MenuSerializableShortcut? shortcut;

  /// Its style, over [Fluent2ComponentThemes.kbd], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.kbd],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final shortcut = this.shortcut;
    return Semantics(
      label: shortcut == null
          ? keys.join(' plus ')
          : rawShortcutLabel(context, shortcut, appleSymbols: false),
      excludeSemantics: true,
      child: Text(
        shortcut == null ? keys.join('+') : rawShortcutLabel(context, shortcut),
        maxLines: 1,
        style: t.caption1.c(t.colors.neutralForeground3),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(
        DiagnosticsProperty<MenuSerializableShortcut>(
          'shortcut',
          shortcut,
          defaultValue: null,
        ),
      );
  }
}
