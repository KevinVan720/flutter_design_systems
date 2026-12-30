import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/menu_row.dart';
import '../../parts/paint.dart';
import '../../parts/route_theme.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../text-field/text_field.dart';

// A palette's caller gives its commands.
export 'package:ui_core/ui_core.dart' show RawCommand;

/// Opens a dialog that finds a page or an action of the app by its name.
///
/// Give it the [commands]; it closes and runs the chosen one. Don't put an action only here: every command needs a
/// button or a link on a page too.
///
/// ```dart
/// showCivicCommandPalette(
///   context: context,
///   commands: [
///     RawCommand(label: 'Your applications', group: 'Pages', onPressed: () {}),
///     RawCommand(label: 'Apply for a permit', group: 'Actions', onPressed: () {}),
///   ],
/// );
/// ```
///
/// [style] is over [CivicThemeData.commandPaletteStyle] and uses only `backgroundColor`, `foregroundColor`,
/// `sideColor`, `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`
/// and `shadows`.
Future<void> showCivicCommandPalette({
  required BuildContext context,
  required List<RawCommand> commands,
  String? labelText,
  String? hintText,
  CivicStyle? style,
}) {
  final t = CivicTheme.of(context);
  final dressed = civicRouteTheme(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: t.isDark
        ? const Color(0xFF000000).withValues(alpha: 0.85)
        : const Color(0xFF0C1116).withValues(alpha: 0.6),
    // Its top stays put while the results change under the typing.
    alignment: Alignment.topCenter,
    palette: (run) => RawCommandPalette(
      focusedByKeysOnly: true,
      commands: commands,
      onSelected: run,
      // Seven and a half rows: a longer list shows it goes on.
      maxHeight: 7.5 * CivicMetrics.controlHeight,
      fieldBuilder: (context, field) => Padding(
        padding: const EdgeInsets.all(CivicSpacing.s16),
        child: CivicTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          labelText:
              labelText ??
              civicLocalizedText(
                context,
                'Find a page or action',
                RawWidgetsLocalizations.of(context).searchFieldLabel,
              ),
          hintText: hintText,
          textInputAction: TextInputAction.go,
          // Enter runs the lit command and the field keeps its input:
          // taken in onEditingComplete, with no onSubmitted.
          onEditingComplete: field.submit,
        ),
      ),
      groupBuilder: (context, group) {
        final c = context.civicTheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            CivicSpacing.s16,
            CivicSpacing.s12,
            CivicSpacing.s16,
            CivicSpacing.s4,
          ),
          child: Semantics(
            header: true,
            child: Text(
              group,
              style: context.civicText.label.copyWith(color: c.textSecondary),
            ),
          ),
        );
      },
      itemBuilder: (context, command, states) => CivicMenuRow(
        label: command.label,
        labelWidget: command.labelWidget,
        states: {...states, if (!command.enabled) WidgetState.disabled},
        icon: switch (command.leading ?? command.data) {
          final IconData glyph => Icon(glyph),
          final Widget glyph => glyph,
          _ => null,
        },
        glyphColumn: commands.any(
          (c) => c.leading != null || c.data is IconData || c.data is Widget,
        ),
        trailing: command.shortcut,
        style: style,
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          CivicSpacing.s16,
          CivicSpacing.s8,
          CivicSpacing.s16,
          CivicSpacing.s16,
        ),
        child: Text(
          RawWidgetsLocalizations.of(context).noResultsLabel,
          style: context.civicText.body.copyWith(
            color: context.civicTheme.textSecondary,
          ),
        ),
      ),
    ),
    surfaceBuilder: (context, palette) => dressed(
      Builder(
        builder: (context) {
          final t = context.civicTheme;
          final so = RawStyleOf([style, t.commandPaletteStyle], const {});
          final shape = civicShape(t, so, RawCorner.medium);
          final top = (MediaQuery.sizeOf(context).height * 0.1).clamp(
            CivicSpacing.s16,
            CivicSpacing.s64 + CivicSpacing.s32,
          );
          return Padding(
            padding: EdgeInsets.fromLTRB(
              CivicSpacing.s16,
              top,
              CivicSpacing.s16,
              CivicSpacing.s16,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: DecoratedBox(
                decoration: civicFloating(
                  color: so.backgroundColor ?? t.background,
                  hairline: so.sideColor ?? t.floatingEdge,
                  dark: t.isDark,
                  shape: shape,
                  shadows: so.shadows,
                ),
                // The rows' faces stop inside the hairline, their corners
                // concentric with the card's.
                child: Padding(
                  padding: const EdgeInsets.all(CivicMetrics.hairline),
                  child: ClipPath.shape(
                    shape: switch (shape) {
                      final RawCornerBorder own => own.inset(
                        const EdgeInsets.all(CivicMetrics.hairline),
                      ),
                      _ => shape,
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: CivicSpacing.s8),
                      child: palette,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
