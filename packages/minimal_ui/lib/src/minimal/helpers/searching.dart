/// What a list of options says while it searches and after an error.
library;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../components/feedback.dart';
import '../glyphs.dart';
import '../localizations.dart';
import '../theme.dart';
import 'kit_paint.dart';

/// A line in place of the rows of a list, [start] from its edge: [lead], then
/// [words].
Widget minimalPanelLine(
  BuildContext context,
  Widget lead,
  String words, {
  double start = MinimalSpacing.s8,
}) {
  final t = context.minimalTheme;
  return Container(
    constraints: const BoxConstraints(minHeight: 32),
    padding: EdgeInsetsDirectional.only(
      start: start,
      end: MinimalSpacing.s8,
      top: MinimalSpacing.s4,
      bottom: MinimalSpacing.s4,
    ),
    child: Row(
      children: [
        lead,
        const SizedBox.square(dimension: MinimalSpacing.s8),
        Expanded(child: Text(words, style: t.bodySmall.c(t.mutedForeground))),
      ],
    ),
  );
}

/// The line while a list searches.
Widget minimalSearching(
  BuildContext context, {
  double start = MinimalSpacing.s8,
}) => minimalPanelLine(
  context,
  const MinimalCircularProgressIndicator(size: 14),
  MinimalLocalizations.of(context).loading,
  start: start,
);

/// The line after a search that failed, and a row to try again.
Widget minimalSearchFailed(
  BuildContext context,
  RawSearchError failed, {
  double start = MinimalSpacing.s8,
  RawStyle? style,
}) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    minimalPanelLine(
      context,
      MinimalGlyph(
        RawGlyph.error,
        size: MinimalIconSize.i14,
        color: context.minimalTheme.mutedForeground,
      ),
      RawWidgetsLocalizations.of(context).searchFailedMessage,
      start: start,
    ),
    MouseRegion(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: failed.retry,
        child: MinimalKitRow(
          states: {if (failed.focused) WidgetState.focused},
          label: Text(MinimalLocalizations.of(context).tryAgain),
          icon: const Icon(LucideIcons.rotateCw),
          start: start,
          style: style,
        ),
      ),
    ),
  ],
);
