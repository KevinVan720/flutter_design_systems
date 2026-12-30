import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'ground.dart';
import 'opening.dart';
import 'page.dart';
import 'route_theme.dart';
import 'select.dart';
import 'search_field.dart';

/// One thing a [WeCommandPalette] can do.
///
/// {@category Navigation}
@immutable
class WeCommand {
  /// A command that reads [label] and does [onPressed].
  const WeCommand({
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
/// [showWeCommandPalette] opens one over the page; put it behind a
/// shortcut and a button. The arrow keys go through the list and Enter does
/// what is marked.
///
/// {@category Navigation}
class WeCommandPalette extends StatefulWidget {
  /// A list of [commands] with a field over it.
  const WeCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// What can be done.
  final List<WeCommand> commands;

  /// The words in the empty field; "Search" in the reader's language when
  /// null.
  final String? hintText;

  /// Called with the command chosen, in place of its
  /// [WeCommand.onPressed].
  final ValueChanged<WeCommand>? onSelected;

  /// Its look over [WeThemeData.commandPaletteStyle]: the ground, the
  /// rows' words, the corner and the padding.
  final WeStyle? style;

  @override
  State<WeCommandPalette> createState() => _WeCommandPaletteState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeCommandPaletteState extends State<WeCommandPalette> {
  final TextEditingController _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [widget.style, theme.commandPaletteStyle];
    final part = WePart(context, layers, const {});
    final words = RawWidgetsLocalizations.of(context);
    final raws = [for (final command in widget.commands) command._raw];
    final chosen = widget.onSelected;
    final icons = widget.commands.any((command) => command.icon != null);
    final phone = weIsPhone(context);
    final open = _OpenPalette.maybeOf(context);
    final radius = open == null
        ? part.corners.card
        : phone
        ? 0.0
        : part.corners.dialog;
    return WeGround.card(
      child: WeOpening(
        animation: open?.animation,
        face: part.rimmed(WeFace(fill: theme.colors.card, radius: radius)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: part.padding(EdgeInsets.zero),
            child: RawCommandPalette(
              commands: raws,
              controller: _typed,
              autofocus: true,
              focusedByKeysOnly: true,
              // The whole page on a phone.
              maxHeight: phone && open != null ? double.maxFinite : 400,
              layoutBuilder: phone && open != null
                  ? (context, field, results) => Column(
                      children: [
                        field,
                        Expanded(child: results),
                      ],
                    )
                  : null,
              onSelected: chosen == null
                  ? null
                  : (raw) => chosen(widget.commands[raws.indexOf(raw)]),
              fieldBuilder: (context, field) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: WeSearchBox(
                        controller: field.controller,
                        focusNode: field.focusNode,
                        hintText: widget.hintText ?? words.searchFieldLabel,
                        onSubmitted: (_) => field.submit(),
                        outlined: false,
                      ),
                    ),
                    if (phone && open != null)
                      WeButton.text(
                        style: const WeStyle(
                          padding: WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 12),
                          ),
                          minimumSize: WidgetStatePropertyAll(Size(0, 36)),
                          textStyle: WidgetStatePropertyAll(
                            TextStyle(fontWeight: FontWeight.w400),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(words.cancelButtonLabel),
                      ),
                  ],
                ),
              ),
              groupBuilder: (context, group) => Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  weSide,
                  12,
                  weSide,
                  3,
                ),
                child: Text(group, style: theme.textTheme.secondary),
              ),
              itemBuilder: (context, command, states) => _row(
                part,
                command,
                // The row that Enter takes; a finger has no Enter to see it for.
                // One an arrow key moved to is marked everywhere.
                RawTapTargets.of(context).inputOn() == RawInput.touch
                    ? states.difference(const {WidgetState.hovered})
                    : states,
                icons: icons,
                keys: !phone,
                layers: layers,
              ),
              emptyBuilder: (context) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  heightFactor: 1,
                  child: Text(
                    words.noResultsLabel,
                    style: theme.textTheme.secondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    WePart part,
    RawCommand command,
    Set<WidgetState> states, {
    required bool icons,
    required bool keys,
    required List<WeStyle?> layers,
  }) => WeMenuRow(
    label: _matched(part, command.label, enabled: command.enabled),
    states: states,
    // The words begin on one line, whatever stands before them.
    leading: icons
        ? ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: command.leading,
            ),
          )
        : null,
    trailing: command.shortcut == null || !keys
        ? null
        : Text(
            command.shortcut!,
            style: TextStyle(color: part.colors.inkFaint),
          ),
    style: weInnerStyle(layers),
  );

  // The letters typed stand out in the words they are found in.
  Widget _matched(WePart part, String label, {required bool enabled}) {
    final typed = _typed.text.trim().toLowerCase();
    final at = typed.isEmpty ? -1 : label.toLowerCase().indexOf(typed);
    if (at < 0 || !enabled) return Text(label);
    final end = math.min(label.length, at + typed.length);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: label.substring(0, at)),
          TextSpan(
            text: label.substring(at, end),
            style: TextStyle(
              color: part.colors.accent,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(text: label.substring(end)),
        ],
      ),
    );
  }
}

// That the list round here is open over the page.
class _OpenPalette extends InheritedWidget {
  const _OpenPalette({required this.animation, required super.child});

  final Animation<double> animation;

  static _OpenPalette? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OpenPalette>();

  @override
  bool updateShouldNotify(_OpenPalette old) => animation != old.animation;
}

/// Opens a [WeCommandPalette] over the page, above the on-screen keyboard: over
/// all of it on a phone. The command chosen is done once it has closed.
///
/// ```dart
/// showWeCommandPalette(
///   context,
///   commands: [WeCommand(label: 'New task', onPressed: addTask)],
/// );
/// ```
///
/// {@category Navigation}
Future<void> showWeCommandPalette(
  BuildContext context, {
  required List<WeCommand> commands,
  String? hintText,
  WeStyle? style,
}) async {
  final theme = WeOverPage.themeOf(context);
  final dressed = weRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<WeCommand>(
        RawModalDialogRoute<WeCommand>(
          motion: weOpeningMotion,
          semanticLabel: RawWidgetsLocalizations.of(context)
              .commandPaletteLabel,
          barrierColor: theme.colors.scrim,
          builder: (context, details) => dressed(
            RawAboveKeyboard(
              child: _OpenPalette(
                animation: details.animation,
                child: Builder(
                  builder: (context) {
                    final list = WeCommandPalette(
                      commands: commands,
                      hintText: hintText,
                      style: style,
                      onSelected: (command) =>
                          Navigator.of(context).pop(command),
                    );
                    return weIsPhone(context)
                        ? ColoredBox(
                            color: theme.colors.card,
                            child: SafeArea(child: list),
                          )
                        : SafeArea(
                            child: _PalettePlace(
                              child: Padding(
                                padding: const EdgeInsets.all(weSide),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 560,
                                  ),
                                  child: list,
                                ),
                              ),
                            ),
                          );
                  },
                ),
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed?.call();
}

/// Where an open command list stands: in the middle across, 96 from the top,
/// or less where it has no room.
class _PalettePlace extends SingleChildRenderObjectWidget {
  const _PalettePlace({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPalettePlace();
}

class _RenderPalettePlace extends RenderShiftedBox {
  _RenderPalettePlace() : super(null);

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final list = child;
    if (list == null) return;
    list.layout(constraints.loosen(), parentUsesSize: true);
    (list.parentData! as BoxParentData).offset = Offset(
      (size.width - list.size.width) / 2,
      math.min(96 - weSide, math.max(0, size.height - list.size.height) / 2),
    );
  }
}
