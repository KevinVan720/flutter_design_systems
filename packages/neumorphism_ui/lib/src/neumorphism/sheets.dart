// Sheets that rise over a page: the action sheet (a short list of what can be done to one thing, and Cancel) and the
// side sheet (a panel from the window's edge, on ui_core's side-sheet route).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'helpers/panel.dart';
import 'localizations.dart';
import 'raised.dart';
import 'theme.dart';
import 'helpers/slot.dart';
import 'helpers/icon_slot.dart';

/// An action of a [NeumorphicActionSheet].
@immutable
class NeumorphicActionSheetAction<T> {
  /// An action called [label].
  const NeumorphicActionSheetAction(
    this.value, {
    required this.label,
    this.icon,
    this.destructive = false,
    this.enabled = true,
  });

  /// The value that [showNeumorphicActionSheet] returns for it.
  final T value;

  /// The label.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it destroys something, such as deleting. It then has a warning mark, and is the last one before Cancel.
  final bool destructive;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A few actions for one thing, at the bottom of a phone or in the middle of a wide window. Open it with
/// [showNeumorphicActionSheet].
///
/// ```dart
/// NeumorphicActionSheet<String>(title: Text('This booking'), actions: const [NeumorphicActionSheetAction('move', label: Text('Move it')), NeumorphicActionSheetAction('cancel', label: Text('Cancel it'), destructive: true)], onSelected: act)
/// ```
class NeumorphicActionSheet<T> extends StatelessWidget {
  /// A sheet with [actions].
  const NeumorphicActionSheet({
    super.key,
    required this.actions,
    required this.onSelected,
    this.title,
    this.message,
    this.onCancel,
    this.cancelLabel,
    this.style,
  });

  /// The actions, in order.
  final List<NeumorphicActionSheetAction<T>> actions;

  /// Called with the value of the chosen action.
  final ValueChanged<T> onSelected;

  /// The title, such as what the actions are for.
  final Widget? title;

  /// The text below the title.
  final Widget? message;

  /// Called when Cancel is pressed; null shows no such button.
  final VoidCallback? onCancel;

  /// The label of that button; null says "Cancel" in the user's language.
  final Widget? cancelLabel;

  /// The style; it overrides [NeumorphicThemeData.menuStyle].
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final words = NeumorphicLocalizations.of(context);
    Widget row(
      Widget label, {
      required VoidCallback? onPressed,
      Widget? icon,
      bool danger = false,
    }) => RawButton(
      onPressed: onPressed,
      semanticLabel: neumorphicStringOf(label),
      excludeSemantics: true,
      builder: (context, states, _) => NeumorphicPanelRow(
        label: label,
        states: states,
        icon: icon,
        danger: danger,
        style: style,
      ),
    );
    // In place it starts on its column's edge and keeps the width it has raised (560); raised, the route keeps it off
    // the screen's edges.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeumorphicPanel(
                style: style,
                semanticLabel: neumorphicStringOf(title),
                maxHeight: MediaQuery.heightOf(context) * .6,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (title != null || message != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
                          child: Column(
                            children: [
                              if (title != null)
                                Semantics(
                                  header: true,
                                  child: neumorphicText(
                                    title!,
                                    textAlign: TextAlign.center,
                                    style: t.textTheme.caption.copyWith(
                                      color: c.textSecondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              if (message != null)
                                neumorphicText(
                                  message!,
                                  textAlign: TextAlign.center,
                                  style: t.textTheme.micro.copyWith(
                                    color: c.textTertiary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      for (final a in actions)
                        row(
                          a.label,
                          icon: a.icon,
                          danger: a.destructive,
                          onPressed: a.enabled
                              ? () => onSelected(a.value)
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
              if (onCancel != null) ...[
                const SizedBox(height: 10),
                NeumorphicPanel(
                  style: style,
                  child: row(
                    cancelLabel ?? Text(words.cancel),
                    onPressed: onCancel,
                    icon: neumorphicGlyph(context, RawGlyph.close),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<NeumorphicActionSheetAction<T>>('actions', actions),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel))
      ..add(
        DiagnosticsProperty<Widget>(
          'cancelLabel',
          cancelLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Shows a [NeumorphicActionSheet] and completes with the value of the chosen action, or with null if the user cancels.
/// Escape, going back and a press outside cancel it too.
///
/// ```dart
/// final choice = await showNeumorphicActionSheet<String>(context, title: 'This booking', actions: actions);
/// ```
Future<T?> showNeumorphicActionSheet<T>(
  BuildContext context, {
  required List<NeumorphicActionSheetAction<T>> actions,
  String? title,
  String? message,
  String? cancelLabel,
  bool useRootNavigator = true,
}) => showNeumorphicBottomSheet<T>(
  context,
  useRootNavigator: useRootNavigator,
  builder: (context) => SafeArea(
    top: false,
    // Its own margin, or the home bar's room where that is more.
    minimum: const EdgeInsets.fromLTRB(8, 0, 8, 8),
    child: NeumorphicActionSheet<T>(
      actions: actions,
      title: neumorphicTextOf(title),
      message: neumorphicTextOf(message),
      cancelLabel: neumorphicTextOf(cancelLabel),
      onSelected: (value) => Navigator.of(context).pop(value),
      onCancel: () => Navigator.of(context).pop(),
    ),
  ),
);
