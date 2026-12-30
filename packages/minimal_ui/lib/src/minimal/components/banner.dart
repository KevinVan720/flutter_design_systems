/// A message that stays in the page.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/text_entry.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'tag.dart';

/// A message that stays in the page, such as "Your trial ends Friday", with an
/// icon in the colour of its [tone]. For a short message that goes away, use
/// `showMinimalSnackBar`.
///
/// A screen reader reads it when it appears.
///
/// ```dart
/// MinimalBanner(tone: MinimalTone.warning, title: Text('Your trial ends Friday'), message: Text('Add a card to keep your projects.'), actions: [MinimalButton(size: MinimalButtonSize.small, onPressed: billing, child: Text('Add card'))])
/// ```
class MinimalBanner extends StatelessWidget {
  /// A message that says [title].
  const MinimalBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = MinimalTone.neutral,
    this.icon,
    this.actions = const [],
    this.onDismissed,
    this.style,
  });

  /// The message, kept short.
  final Widget title;

  /// More text under [title].
  final Widget? message;

  /// What it means, which gives the icon and its colour.
  final MinimalTone tone;

  /// The icon at the start; null uses the one of [tone].
  final Widget? icon;

  /// One or two small buttons under the text.
  final List<Widget> actions;

  /// Called by a close button; null leaves the button out. Your app removes the
  /// message.
  final VoidCallback? onDismissed;

  /// Its style, over [MinimalComponentThemes.banner]. `textStyle` is for
  /// [title].
  ///
  /// Doesn't use `foregroundColor`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  // The tone's mark: the theme's status glyph, the accent's own sparkle.
  static Widget _glyph(MinimalTone tone) => switch (tone) {
    MinimalTone.neutral => const MinimalGlyph(RawGlyph.info),
    MinimalTone.primary => const Icon(LucideIcons.sparkles),
    MinimalTone.success => const MinimalGlyph(RawGlyph.success),
    MinimalTone.warning => const MinimalGlyph(RawGlyph.warning),
    MinimalTone.destructive => const MinimalGlyph(RawGlyph.error),
  };

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.banner], const {});
    final colours = t.tone(tone);
    final shape = so.outline(t, RawCorner.medium);
    final rim = so.borderSide(t.border, t.hairline);
    final message = this.message;
    final dismiss = onDismissed;
    final titleStyle = so.text(t.body.medium, t.foreground);
    final padding =
        so.paddingIn(context) ??
        EdgeInsetsDirectional.fromSTEB(
          MinimalSpacing.s12,
          MinimalSpacing.s12,
          dismiss == null ? MinimalSpacing.s8 : MinimalSpacing.s12,
          MinimalSpacing.s12,
        );
    final body = Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The glyph keeps its size and centres on the title's first
          // line, however large the text grows.
          SizedBox(
            height: minimalLineHeight(context, titleStyle),
            child: Center(
              widthFactor: 1,
              child: minimalGlyph(
                icon ?? _glyph(tone),
                size: so.iconSize ?? MinimalIconSize.i16,
                color: tone == MinimalTone.neutral
                    ? t.mutedForeground
                    : colours.foreground,
              ),
            ),
          ),
          const SizedBox.square(dimension: MinimalSpacing.s8 + 2),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                minimalText(title, style: titleStyle),
                if (message != null) ...[
                  const SizedBox.square(dimension: MinimalSpacing.s2),
                  minimalText(message, style: t.bodySmall.c(t.mutedForeground)),
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox.square(dimension: MinimalSpacing.s12),
                  Wrap(
                    spacing: MinimalSpacing.s8,
                    runSpacing: MinimalSpacing.s8,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
          if (dismiss != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s4),
            MinimalIconButton(
              const MinimalGlyph(RawGlyph.close),
              size: MinimalButtonSize.small,
              variant: MinimalIconButtonVariant.ghost,
              style: MinimalStyle(
                shape: WidgetStatePropertyAll(
                  MinimalShapes.inset(
                    shape,
                    padding.resolve(Directionality.of(context)).top,
                  ),
                ),
              ),
              semanticLabel: MinimalLocalizations.of(context).dismissAlert,
              onPressed: dismiss,
            ),
          ],
        ],
      ),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      // A style's `minimumSize`, `fixedSize` and `maximumSize` hold the
      // banner's box.
      child: so.sized(
        DecoratedBox(
          decoration: minimalFrame(
            shape,
            fill: so.backgroundColor ?? t.card,
            side: rim,
            shadows: so.lift(t, null),
          ),
          child: MinimalBackgroundFill(
            fill: so.backgroundColor ?? t.card,
            child: body,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.neutral,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismissed', onDismissed))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
