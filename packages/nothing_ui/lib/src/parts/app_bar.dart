import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'link.dart' show nothingLinkFace;
import 'page.dart';

/// The bar at the top of a page, with a title and buttons. On a page that was
/// opened from another one it has a back button. For a large title that gets
/// smaller when the page scrolls, use a [NothingSliverAppBar].
///
/// ```dart
/// NothingAppBar(
///   title: const Text('Task details'),
///   actions: [
///     NothingIconButton.plain(
///       icon: const NothingIcon(NothingIcons.more),
///       semanticLabel: 'More',
///       onPressed: more,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class NothingAppBar extends StatelessWidget {
  /// A bar with [title].
  const NothingAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.maxWidth = nothingPageWidth,
    this.style,
  });

  /// The title.
  final Widget? title;

  /// What is before the title, in place of the back button.
  final Widget? leading;

  /// The buttons at the end.
  final List<Widget> actions;

  /// Whether it has a back button where one can go back.
  final bool automaticallyImplyLeading;

  /// The largest distance between the title and the buttons: give it the width
  /// of the page's content. [double.infinity] puts them at the ends of the bar.
  final double maxWidth;

  /// Its style, over [NothingThemeData.appBarStyle]: the background, which is
  /// none by default, the title's text and the space around it.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).appBarStyle,
    ], const {});
    final back =
        leading ?? (automaticallyImplyLeading ? nothingBack(context) : null);
    final margin = nothingPageMargin(context);
    final phone = margin < 20;
    final room = part.padding(
      // As high as the bar whose title shrinks into it.
      EdgeInsetsDirectional.symmetric(
        vertical: math.max(
          0,
          (nothingBarHeight(part, back: back != null) - part.height) / 2,
        ),
      ).add(
        EdgeInsetsDirectional.only(
          start:
              margin +
              (!phone
                  ? 0
                  : back == null
                  ? 8
                  : 0),
          end: margin + (phone ? 4 : 0),
        ),
      ),
    );
    return ColoredBox(
      color: part.look.backgroundColor ?? part.colors.page.withValues(alpha: 0),
      child: SafeArea(
        bottom: false,
        child: Center(
          heightFactor: 1,
          child: Container(
            padding: room,
            constraints: BoxConstraints(
              minHeight: part.height + room.vertical,
              maxWidth: maxWidth + room.horizontal,
            ),
            child: Row(
              children: [
                if (back != null) ...[
                  back,
                  SizedBox(width: nothingBackGap(context, 4)),
                ],
                Expanded(
                  child: title == null
                      ? const SizedBox.shrink()
                      : Semantics(
                          container: true,
                          header: true,
                          child: RawWholeLetters(
                            child: nothingWords(
                              title!,
                              style: part.text(
                                nothingBarTitle(part),
                                part.ink(part.colors.ink),
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ),
                ),
                for (final action in actions) ...[
                  const SizedBox(width: 8),
                  action,
                ],
              ],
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
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DoubleProperty('maxWidth', maxWidth, defaultValue: nothingPageWidth),
      )
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// A step of a [NothingBreadcrumb].
///
/// {@category Navigation}
@immutable
class NothingCrumb {
  /// A step called [label].
  const NothingCrumb({required this.label, this.onPressed});

  /// Its label.
  final String label;

  /// Called when pressed; null for the current page.
  final VoidCallback? onPressed;
}

/// Where a page is in an app, as links to the pages above it.
///
/// ```dart
/// NothingBreadcrumb(
///   crumbs: [
///     NothingCrumb(label: 'Projects', onPressed: openProjects),
///     const NothingCrumb(label: 'Field guide'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class NothingBreadcrumb extends StatelessWidget {
  /// The steps of [crumbs].
  const NothingBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The steps, the current page last.
  final List<NothingCrumb> crumbs;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.linkStyle]: the text, the space around
  /// it and the mouse cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).linkStyle];
    final c = NothingTheme.of(context).colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: RawTapTargetScope(
        // An arrow stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 4,
          children: [
            for (final (index, crumb) in crumbs.indexed)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (index > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: NothingIcon(
                            NothingIcons.chevronEnd,
                            size: 15,
                            color: c.inkFaint,
                          ),
                        ),
                      ),
                    ),
                  Flexible(
                    child: _crumb(
                      context,
                      layers,
                      crumb,
                      first: index == 0,
                      last: index == crumbs.length - 1,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _crumb(
    BuildContext context,
    List<NothingStyle?> layers,
    NothingCrumb crumb, {
    required bool first,
    required bool last,
  }) {
    Widget words(NothingPart part, {required bool here}) => Padding(
      padding: part.padding(
        // The first word stands on the edge of what is above and below it.
        EdgeInsetsDirectional.fromSTEB(first ? 1 : 4, 4, 4, 4),
      ),
      child: NothingWords(
        style: part.text(
          part.type.label,
          part.ink(
            here || part.isOver ? part.colors.ink : part.colors.inkMuted,
          ),
        ),
        child: Text(crumb.label),
      ),
    );
    if (last || crumb.onPressed == null) {
      return Semantics(
        selected: last,
        child: words(NothingPart(context, layers, const {}), here: true),
      );
    }
    return RawButton(
      role: RawButtonRole.link,
      onPressed: crumb.onPressed,
      mouseCursor: NothingPart.cursor(layers),
      builder: (context, states, _) {
        final part = NothingPart(context, layers, states);
        return NothingPressable(
          child: part.surface(
            nothingLinkFace(part),
            rim: false,
            child: words(part, here: false),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('crumbs', crumbs.length))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The height of a page's bar, with a [back] button or without one.
double nothingBarHeight(NothingPart part, {required bool back}) =>
    part.isCompact
    ? 72
    : back
    ? 48
    : 56;

/// The space between the back button and the title, which gets smaller when the
/// arrow grows with the text size.
double nothingBackGap(BuildContext context, double usual) =>
    usual + math.max(0, MediaQuery.textScalerOf(context).scale(24) - 24) / 2;

/// The style of the title in a page's bar.
TextStyle nothingBarTitle(NothingPart part) {
  final large = part.type.display;
  return NothingTextTheme.sized(
    large,
    large.fontSize! * (part.isCompact ? 0.64 : 0.55),
  );
}

/// The back button of a page, or null if there is no page before it.
Widget? nothingBack(BuildContext context) =>
    ModalRoute.canPopOf(context) ?? false
    ? NothingIconButton.plain(
        icon: const NothingIcon(NothingIcons.back),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: () => Navigator.maybePop(context),
      )
    : null;
