import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'float.dart';
import 'select.dart';
import 'text_field.dart';

/// One thing a [BacklitCommandPalette] can do.
///
/// {@category Navigation}
@immutable
class BacklitCommand {
  /// A command that reads [label] and does [onPressed].
  const BacklitCommand({
    required this.label,
    required this.onPressed,
    this.icon,
    this.group,
    this.keywords = const [],
    this.shortcut,
  });

  /// Its words.
  final String label;

  /// What it does; null turns it off.
  final VoidCallback? onPressed;

  /// An icon before its words.
  final Widget? icon;

  /// The heading it stands under.
  final String? group;

  /// Other words that find it.
  final List<String> keywords;

  /// The keys that do the same, shown at the row's end.
  final String? shortcut;

  RawCommand get _raw => RawCommand(
    label: label,
    leading: icon,
    onPressed: onPressed,
    group: group,
    keywords: keywords,
    shortcut: shortcut,
    enabled: onPressed != null,
  );
}

/// Everything an app can do in one list that is searched by typing.
///
/// [showBacklitCommandPalette] opens one over the page; put it behind a
/// shortcut and a button. The arrow keys go through the list and Enter does
/// what is marked.
///
/// {@category Navigation}
class BacklitCommandPalette extends StatelessWidget {
  /// A list of [commands] with a field over it.
  const BacklitCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// What can be done.
  final List<BacklitCommand> commands;

  /// The words in the empty field; "Search" in the reader's language when
  /// null.
  final String? hintText;

  /// Called with the command chosen, in place of its
  /// [BacklitCommand.onPressed].
  final ValueChanged<BacklitCommand>? onSelected;

  /// Its look over [BacklitThemeData.commandPaletteStyle]: the light of its
  /// field, the face, the rows' words, the corner and the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) => _build(context, null);

  Widget _build(BuildContext context, Animation<double>? animation) {
    final theme = BacklitTheme.of(context);
    final layers = [style, theme.commandPaletteStyle];
    final part = BacklitPart(context, layers, const {});
    final c = part.colors;
    final row = backlitItemStyle(style ?? theme.commandPaletteStyle);
    final raws = [for (final command in commands) command._raw];
    final chosen = onSelected;
    final icons = commands.any((command) => command.icon != null);
    final phone = part.isTouch && MediaQuery.sizeOf(context).shortestSide < 600;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: BacklitFloat(
        part: part,
        animation: animation,
        dimmed: animation == null ? const Color(0x00000000) : c.scrim,
        face: BacklitFace(
          fill: c.panel,
          radius: 30,
          touch: 0,
          lamp: part.isPlain ? null : const BacklitLamp(power: 0.26, gap: 28),
          edge: part.isPlain ? backlitPlainEdge(part) : null,
        ),
        child: Padding(
          padding: part.padding(const EdgeInsets.all(14)),
          child: RawCommandPalette(
            commands: raws,
            autofocus: true,
            maxHeight: 360,
            onSelected: chosen == null
                ? null
                : (raw) => chosen(commands[raws.indexOf(raw)]),
            fieldBuilder: (context, field) => BacklitTextField(
              controller: field.controller,
              focusNode: field.focusNode,
              style: part.effects.asStyle(),
              hintText:
                  hintText ??
                  RawWidgetsLocalizations.of(context).searchFieldLabel,
              leading: const BacklitIcon(BacklitIcons.search),
              onSubmitted: (_) => field.submit(),
            ),
            groupBuilder: (context, group) => Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(13, 14, 13, 6),
              child: Text(
                group,
                style: theme.textTheme.caption.copyWith(color: c.inkMuted),
              ),
            ),
            itemBuilder: (context, command, states) => BacklitMenuRow(
              label: Text(command.label),
              states: states,
              leading:
                  command.leading ?? (icons ? const SizedBox(width: 18) : null),
              // A phone has no keys to press.
              trailing: command.shortcut == null || phone
                  ? null
                  : Text(command.shortcut!),
              style: row,
            ),
            emptyBuilder: (context) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 20),
              child: Text(
                RawWidgetsLocalizations.of(context).noResultsLabel,
                style: theme.textTheme.body.copyWith(color: c.inkMuted),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// Opens a [BacklitCommandPalette] over the page, above the on-screen
/// keyboard. The command chosen is done once it has closed.
///
/// ```dart
/// showBacklitCommandPalette(
///   context,
///   commands: [BacklitCommand(label: 'New task', onPressed: addTask)],
/// );
/// ```
///
/// {@category Navigation}
Future<void> showBacklitCommandPalette(
  BuildContext context, {
  required List<BacklitCommand> commands,
  String? hintText,
  BacklitStyle? style,
}) async {
  final theme = BacklitTheme.of(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<BacklitCommand>(
        RawModalDialogRoute<BacklitCommand>(
          motion: backlitOpeningMotion,
          semanticLabel: RawWidgetsLocalizations.of(context)
              .commandPaletteLabel,
          barrierColor: theme.colors.scrim,
          builder: (context, details) => BacklitTheme(
            data: theme,
            child: RawAboveKeyboard(
              child: SafeArea(
                child: Align(
                  alignment: const Alignment(0, -0.6),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Builder(
                      builder: (context) => BacklitCommandPalette(
                        commands: commands,
                        hintText: hintText,
                        style: style,
                        onSelected: (command) =>
                            Navigator.of(context).pop(command),
                      )._build(context, details.animation),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed?.call();
}
