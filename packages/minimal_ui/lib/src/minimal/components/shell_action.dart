// The app's one act from every place of a MinimalAppShell, in a file of its
// own so a copy of the shell keeps the package's act.
import 'package:flutter/widgets.dart';

import 'app_shell.dart';

/// The most important action of an app, for a [MinimalAppShell].
///
/// ```dart
/// MinimalShellAction(icon: const Icon(LucideIcons.plus), label: 'Add a book', onPressed: (context) => Navigator.of(context).push(MinimalPageRoute<void>(builder: (context) => const BookForm())))
/// ```
@immutable
class MinimalShellAction {
  /// An action with [icon].
  const MinimalShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    this.primary = false,
    this.key,
  });

  /// The icon.
  final Widget icon;

  /// Called when pressed, with the context of the button.
  final void Function(BuildContext context) onPressed;

  /// The label in the sidebar, and the name for a screen reader elsewhere;
  /// [MinimalLocalizations.create] when null.
  final String? label;

  /// Whether its button is in the accent colour.
  final bool primary;

  /// The key of the button.
  final Key? key;
}
