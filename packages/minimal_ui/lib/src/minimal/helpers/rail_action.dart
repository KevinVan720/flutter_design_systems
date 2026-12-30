import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../components/pressable.dart';
import '../components/app_shell.dart';
import 'styled.dart';
import '../localizations.dart';
import 'slots.dart';
import '../theme.dart';
import '../components/shell_action.dart';

/// The main action of a [MinimalAppShell], at the top of its rail.
class MinimalRailAction extends StatelessWidget {
  /// A button for [action].
  const MinimalRailAction({super.key, required this.action});

  /// The action.
  final MinimalShellAction action;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return MinimalPressable(
      key: action.key,
      onPressed: () => action.onPressed(context),
      semanticLabel: action.label ?? MinimalLocalizations.of(context).create,
      child: Container(
        width: MinimalChromeMetrics.tabAction,
        height: MinimalChromeMetrics.tabAction,
        decoration: minimalFrame(
          t.shapes.small,
          fill: action.primary ? t.primary : t.foreground,
        ),
        child: minimalGlyph(
          action.icon,
          color: action.primary ? t.primaryForeground : t.background,
        ),
      ),
    );
  }
}
