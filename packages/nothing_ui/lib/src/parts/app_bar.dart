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

/// The bar at the top of a page: its name, a way back and the page's actions.
///
/// It lies on the page without a face of its own. On a page that was opened
/// from another it brings a button back. For a page with a large title that
/// shrinks into the bar take a [NothingSliverAppBar].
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

  /// The page's name.
  final Widget? title;

  /// What stands before it, in place of the button back.
  final Widget? leading;

  /// Buttons at its end.
  final List<Widget> actions;

  /// Whether a page that can be left gets a button back.
  final bool automaticallyImplyLeading;

  /// How far its name and its buttons stand apart at most: as wide as what the
  /// page holds, in the middle of the bar. [double.infinity] puts them at the
  /// bar's ends.
  final double maxWidth;

  /// Its look over [NothingThemeData.appBarStyle]: the face, none unless it is
  /// given, the title's words and the padding.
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

/// One step of a [NothingBreadcrumb].
///
/// {@category Navigation}
@immutable
class NothingCrumb {
  /// A step that reads [label].
  const NothingCrumb({required this.label, this.onPressed});

  /// Its words.
  final String label;

  /// Goes there; null for the page that is open.
  final VoidCallback? onPressed;
}

/// The way from an app's first page to the one that is open.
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
  /// The way along [crumbs]; the last is the page that is open.
  const NothingBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The steps, the first page first.
  final List<NothingCrumb> crumbs;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its look over [NothingThemeData.linkStyle]: the words and the
  /// padding.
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

/// How high a page's bar is: 72 on a desktop, on a phone 56, and 48 where it has
/// a way [back]. Not exported.
double nothingBarHeight(NothingPart part, {required bool back}) =>
    part.isCompact
    ? 72
    : back
    ? 48
    : 56;

/// How far a page's name stands from the button back in front of it. The arrow
/// grows with large text and the button does not, so the name makes room. Not
/// exported.
double nothingBackGap(BuildContext context, double usual) =>
    usual + math.max(0, MediaQuery.textScalerOf(context).scale(24) - 24) / 2;

/// The name of a page in its bar: the large one, small. Not exported.
TextStyle nothingBarTitle(NothingPart part) {
  final large = part.type.display;
  return NothingTextTheme.sized(
    large,
    large.fontSize! * (part.isCompact ? 0.64 : 0.55),
  );
}

/// The button back on a page that can be left; null on one that can't. Not
/// exported.
Widget? nothingBack(BuildContext context) =>
    ModalRoute.canPopOf(context) ?? false
    ? NothingIconButton.plain(
        icon: const NothingIcon(NothingIcons.back),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: () => Navigator.maybePop(context),
      )
    : null;
