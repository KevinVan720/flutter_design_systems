import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';

import '../chrome_metrics.dart';
import '../localizations.dart';
import '../parts/cap.dart';
import '../parts/hit_slop.dart';
import '../theme.dart';
import 'account.dart';
import 'icon-button/round_button.dart';
import 'pressable/pressable.dart';
import 'sheet.dart';
import 'sheet_page.dart';
import '../parts/styled.dart';
import '../parts/words.dart';

/// The back button of a page, or the close button of a sheet or a full-screen
/// dialog.
///
/// On a phone it is a round button. On a desktop it is an arrow with the
/// [label] above the title. A [FrostedAppBar] has it by itself.
///
/// ```dart
/// FrostedBack(label: 'Activity', onPressed: () => Navigator.of(context).maybePop())
/// ```
class FrostedBack extends StatelessWidget {
  /// A back or close button.
  const FrostedBack({
    required this.onPressed,
    this.label,
    this.close = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Called when it is pressed, usually to go back.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The page to which it goes back, as "Home"; null uses the `backLabel` of
  /// the bar.
  final String? label;

  /// Whether it closes something, instead of going back.
  final bool close;

  /// Its style, over [FrostedComponentThemes.appBar], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.appBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final where = label ?? _BackLabel.of(context);
    final spoken = close
        ? RawWidgetsLocalizations.of(context).closeButtonLabel
        : where == null
        ? RawWidgetsLocalizations.of(context).backButtonTooltip
        : FrostedLocalizations.of(context).backTo(where);
    if (FrostedSheetShell.around(context)) {
      return FrostedIconButton(
        focusNode: focusNode,
        autofocus: autofocus,
        FrostedGlyph(close ? RawGlyph.close : RawGlyph.back),
        semanticLabel: spoken,
        size: FrostedIconButtonSize.small,
        onPressed: onPressed,
      );
    }
    if (!FrostedBreakpoints.isWide(context)) {
      return FrostedIconButton(
        focusNode: focusNode,
        autofocus: autofocus,
        FrostedGlyph(close ? RawGlyph.close : RawGlyph.back),
        semanticLabel: spoken,
        onPressed: onPressed,
      );
    }
    // The crumb: its chevron 2 from its word, the whole pulled 3 into the
    // gutter (a row keeps no negative gap, so the pull is the row's).
    final pull = Directionality.of(context) == TextDirection.rtl
        ? FrostedChromeMetrics.crumbPull
        : -FrostedChromeMetrics.crumbPull;
    final crumb = Transform.translate(
      offset: Offset(pull, 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedChromeMetrics.crumbGap,
        children: [
          FrostedGlyph(
            close ? RawGlyph.close : RawGlyph.back,
            size: FrostedChromeMetrics.crumbGlyph,
            color: t.colorScheme.textTertiary,
          ),
          frostedCapCentred(
            Text(
              close
                  ? RawWidgetsLocalizations.of(context).closeButtonLabel
                  : where ??
                        RawWidgetsLocalizations.of(context).backButtonTooltip,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: spoken,
      role: FrostedPressRole.link,
      child: crumb,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('close', value: close, ifTrue: 'close'));
  }
}

/// Gives the `backLabel` of a bar to its [FrostedBack].
class _BackLabel extends InheritedWidget {
  const _BackLabel({required this.label, required super.child});

  final String? label;

  static String? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BackLabel>()?.label;

  @override
  bool updateShouldNotify(_BackLabel oldWidget) => label != oldWidget.label;
}

/// The bar at the top of a page, as the route needs it:
///
/// - on a first page the [caption] and the [title] in large text, with the bell
///   and the avatar at the end,
/// - on a page that was opened, the back button and the [title],
/// - on a sheet, the title and a close button.
///
/// Leave [leading] null, because the back or close button is there by itself.
/// The bell and the avatar come from the [FrostedAccountScope] of the app.
///
/// ```dart
/// FrostedAppBar(title: Text('Spending'), caption: Text('October 2026'))
/// ```
///
/// ```dart
/// FrostedAppBar(title: Text('Account'), backLabel: 'Home')
/// ```
class FrostedAppBar extends StatelessWidget {
  /// A bar with a [title].
  const FrostedAppBar({
    this.style,
    super.key,
    this.title,
    this.caption,
    this.leading,
    this.backLabel,
    this.actions = const [],
    this.bellKey,
    this.avatarKey,
  }) : _greeting = false;

  /// A greeting for the start page, with a [subtitle] above it, such as the
  /// day.
  ///
  /// ```dart
  /// FrostedAppBar.greeting(title: Text('Good evening, Maren'), subtitle: Text('Wednesday, October 28'))
  /// ```
  const FrostedAppBar.greeting({
    required Widget this.title,
    Widget? subtitle,
    this.actions = const [],
    this.bellKey,
    this.avatarKey,
    this.style,
    super.key,
  }) : caption = subtitle,
       leading = null,
       backLabel = null,
       _greeting = true;

  /// The title of the page.
  final Widget? title;

  /// The text above the title on a first page, such as the month.
  final Widget? caption;

  /// Replaces the back or close button of the route.
  final Widget? leading;

  /// The page to which the back button goes, as "Home".
  final String? backLabel;

  /// The buttons of the page, before the bell and the avatar: two at most.
  final List<Widget> actions;

  /// The key of the bell.
  final Key? bellKey;

  /// The key of the avatar.
  final Key? avatarKey;

  final bool _greeting;

  /// The text above the title of [FrostedAppBar.greeting].
  Widget? get subtitle => _greeting ? caption : null;

  /// No bar, for a page whose route would have one: `FrostedScaffold(topBar:
  /// FrostedAppBar.none)`.
  static const Widget none = SizedBox.shrink(
    key: ValueKey<String>('frosted:top-bar:none'),
  );

  /// The back or close button for the page at [context]: a back button on a
  /// page that was opened, a close button on a sheet or a full-screen dialog,
  /// and null on a first page.
  static Widget? autoLeading(BuildContext context, {Key? key, String? label}) {
    // The page's own route, not its navigator: a root stays exitless while a
    // sheet or a page stands over it.
    final register = RawRoutePresentation.of(context);
    if (register == RawRoutePresentation.root) return null;
    final close =
        register == RawRoutePresentation.sheet &&
        !FrostedSheetPage.closesBack(context);
    return FrostedBack(
      key: key,
      label: label,
      close: close,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }

  /// Its style, over [FrostedComponentThemes.appBar], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.appBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    assert(
      actions.length <= 2,
      'A top bar carries at most two actions; a third has no place in it.',
    );
    final t = context.frostedTheme;
    final wide = FrostedBreakpoints.isWide(context);
    final register = RawRoutePresentation.of(context);
    final account = FrostedAccountScope.maybeOf(context);

    if (register == RawRoutePresentation.sheet &&
        FrostedSheetShell.around(context)) {
      final exit = leading ?? autoLeading(context);
      final back = FrostedSheetPage.closesBack(context);
      return _BackLabel(
        label: backLabel,
        child: FrostedSheetHead(
          title: title ?? const SizedBox.shrink(),
          leading: back ? exit : null,
          close: back ? null : exit,
          actions: actions,
        ),
      );
    }

    Widget frame(Widget child) => Padding(
      padding: wide
          ? const EdgeInsets.only(
              top: FrostedChromeMetrics.barTopWide,
              bottom: FrostedChromeMetrics.barBottomWide,
            )
          : const EdgeInsets.symmetric(vertical: FrostedChromeMetrics.barInset),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: FrostedChromeMetrics.barControl,
        ),
        child: child,
      ),
    );

    // The last act's face stands on the trailing keyline, its target growing
    // inward (a 36 face centred in its target stood inside the line); the
    // account's marks place their own.
    Widget? end(List<Widget> parts) => parts.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: FrostedChromeMetrics.barEndGap,
            children: [
              ...parts.take(parts.length - 1),
              if (parts.last is FrostedAccountMarks)
                parts.last
              else
                FrostedTargetSide(
                  alignment: AlignmentDirectional.centerEnd,
                  child: parts.last,
                ),
            ],
          );

    if (register == RawRoutePresentation.root) {
      final words = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: wide
            ? FrostedChromeMetrics.captionGapWide
            : FrostedChromeMetrics.captionGap,
        children: [
          if (caption != null)
            frostedText(
              context,
              caption!,
              t.textTheme.labelMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          Semantics(
            header: true,
            child: frostedText(
              context,
              title ?? const SizedBox.shrink(),
              wide ? t.textTheme.headlineMedium : t.textTheme.headlineSmall,
              maxLines: _greeting ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              cap: true,
            ),
          ),
        ],
      );
      return frame(
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: FrostedChromeMetrics.barGap,
          children: [
            Expanded(child: words),
            ?end([
              ...actions,
              if (account != null)
                FrostedAccountMarks(
                  account: account,
                  bellKey: bellKey,
                  avatarKey: avatarKey,
                ),
            ]),
          ],
        ),
      );
    }

    // A pushed page, or a full-screen cover.
    final lead = leading ?? autoLeading(context);
    if (wide) {
      return _BackLabel(
        label: backLabel,
        child: frame(
          Row(
            spacing: FrostedChromeMetrics.barGap,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: FrostedChromeMetrics.crumbTitleGap,
                  children: [
                    ?lead,
                    if (title != null)
                      Semantics(
                        header: true,
                        child: frostedText(
                          context,
                          title!,
                          t.textTheme.headlineMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          cap: true,
                        ),
                      ),
                  ],
                ),
              ),
              ?end([
                ...actions,
                if (account != null)
                  FrostedAccountMarks(
                    account: account,
                    bellKey: bellKey,
                    avatarKey: avatarKey,
                  ),
              ]),
            ],
          ),
        ),
      );
    }
    // The title stays centred between the back button and a space as wide
    // (`.top--detail`: 40, the title, 40); the page's actions take that
    // space when it has any.
    final trailing = end(actions);
    // The back's column, and the balancing one, are at least its touch
    // target wide (the floor, 40), so the back stands in its whole
    // target.
    final column = math.max(
      FrostedChromeMetrics.detailColumn,
      FrostedBreakpoints.hitTargetOf(context),
    );
    return _BackLabel(
      label: backLabel,
      child: frame(
        Row(
          spacing: FrostedChromeMetrics.barGap,
          children: [
            // The back's face stands on the leading keyline, its target
            // growing toward the title.
            SizedBox(
              width: column,
              child: lead == null
                  ? null
                  : FrostedTargetSide(
                      alignment: AlignmentDirectional.centerStart,
                      child: Center(child: lead),
                    ),
            ),
            Expanded(
              child: title == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      header: true,
                      child: frostedText(
                        context,
                        title!,
                        t.textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        cap: true,
                      ),
                    ),
            ),
            if (trailing == null)
              SizedBox(width: column)
            else
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: FrostedChromeMetrics.detailColumn,
                ),
                child: trailing,
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('caption', caption))
      ..add(StringProperty('backLabel', backLabel))
      ..add(DiagnosticsProperty<Key>('bellKey', bellKey, defaultValue: null))
      ..add(
        DiagnosticsProperty<Key>('avatarKey', avatarKey, defaultValue: null),
      );
  }
}
