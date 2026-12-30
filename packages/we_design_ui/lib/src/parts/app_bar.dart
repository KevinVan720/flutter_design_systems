import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'link.dart' show weLinkFace;
import 'page.dart';
import 'row_face.dart' show WeRowArrow;

/// The bar at the top of a page: its name in the middle, a way back at the start
/// and the page's actions at the end.
///
/// It is as grey as the page. On a page that was opened from another it brings a
/// button back. For a page that scrolls under it take a [WeSliverAppBar].
///
/// ```dart
/// WeAppBar(
///   title: const Text('Task details'),
///   actions: [
///     WeIconButton(
///       icon: const WeIcon(WeIcons.more),
///       semanticLabel: 'More',
///       onPressed: more,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class WeAppBar extends StatelessWidget {
  /// A bar with [title].
  const WeAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.maxWidth = wePageWidth,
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

  /// Its look over [WeThemeData.appBarStyle]: the ground, the title's words
  /// and the padding.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).appBarStyle,
    ], const {});
    final margin = wePageMargin(context);
    return ColoredBox(
      color: part.look.backgroundColor ?? part.colors.page,
      child: SafeArea(
        bottom: false,
        child: Center(
          heightFactor: 1,
          child: Container(
            constraints: BoxConstraints(maxWidth: maxWidth + 2 * margin),
            // The bar's own room at the sides is a phone's.
            padding: EdgeInsets.symmetric(
              horizontal: math.max(0, margin - weSide),
            ),
            child: SizedBox(
              height: weBarHeight(context),
              child: weBarRow(
                context,
                part,
                leading:
                    leading ??
                    (automaticallyImplyLeading ? weBack(context) : null),
                title: title,
                actions: actions,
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
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: wePageWidth))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// One step of a [WeBreadcrumb].
///
/// {@category Navigation}
@immutable
class WeCrumb {
  /// A step that reads [label].
  const WeCrumb({required this.label, this.onPressed});

  /// Its words.
  final String label;

  /// Goes there; null for the page that is open.
  final VoidCallback? onPressed;
}

/// The way from an app's first page to the one that is open.
///
/// ```dart
/// WeBreadcrumb(
///   crumbs: [
///     WeCrumb(label: 'Projects', onPressed: openProjects),
///     const WeCrumb(label: 'Field guide'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class WeBreadcrumb extends StatelessWidget {
  /// The way along [crumbs]; the last is the page that is open.
  const WeBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The steps, the first page first.
  final List<WeCrumb> crumbs;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its look over [WeThemeData.linkStyle]: the words and the
  /// padding.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).linkStyle];
    final c = WeTheme.of(context).colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: RawTapTargetScope(
        // As wide as its word: a wider step moves it away from its arrow.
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
                      // Room for the line of focus round the word beside it.
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: WeRowArrow(color: c.inkFaint),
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
    List<WeStyle?> layers,
    WeCrumb crumb, {
    required bool first,
    required bool last,
  }) {
    Widget words(WePart part, {required bool here}) => Padding(
      padding: part.padding(
        // The first word stands on the edge of what is above and below it.
        EdgeInsetsDirectional.fromSTEB(first ? 0 : 4, 4, 4, 4),
      ),
      child: Text(
        crumb.label,
        style: part.text(
          part.type.secondary,
          part.ink(here ? part.colors.ink : part.colors.link),
        ),
      ),
    );
    if (last || crumb.onPressed == null) {
      return Semantics(
        selected: last,
        child: words(WePart(context, layers, const {}), here: true),
      );
    }
    return RawButton(
      role: RawButtonRole.link,
      onPressed: crumb.onPressed,
      mouseCursor: WePart.cursor(layers),
      builder: (context, states, _) {
        final part = WePart(context, layers, states);
        return WePressable(
          minSize: RawTapTargets.of(context).sizeOn(),
          child: WeSurface(
            face: part.face(weLinkFace(part), rim: false),
            // As far before the first word as after it.
            overhang: !first || part.look.padding(part.direction) != null
                ? EdgeInsets.zero
                : const EdgeInsetsDirectional.only(start: 4)
                      .resolve(part.direction),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// How high a page's bar is: 44, and more where the text is large. Not exported.
double weBarHeight(BuildContext context) =>
    math.max(44, MediaQuery.textScalerOf(context).scale(17) * 1.4 + 12);

/// What stands in a page's bar: the title in the middle as long as there is
/// room for that. Not exported.
Widget weBarRow(
  BuildContext context,
  WePart part, {
  required Widget? leading,
  required Widget? title,
  required List<Widget> actions,
}) => Padding(
  // An icon button brings 10 of the 16 at the sides.
  padding: part.padding(const EdgeInsets.symmetric(horizontal: 6)),
  child: NavigationToolbar(
    centerMiddle: true,
    middleSpacing: 8,
    leading: leading == null
        ? null
        : Center(widthFactor: 1, heightFactor: 1, child: leading),
    middle: title == null
        ? null
        : Semantics(
            container: true,
            header: true,
            child: RawWholeLetters(
              child: weWords(
                title,
                style: part.text(part.type.title, part.ink(part.colors.ink)),
                maxLines: 1,
              ),
            ),
          ),
    trailing: actions.isEmpty
        ? null
        : Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: actions),
  ),
);

/// The button back on a page that can be left; null on one that can't. Not
/// exported.
Widget? weBack(BuildContext context) => ModalRoute.canPopOf(context) ?? false
    ? WeIconButton(
        icon: const WeIcon(WeIcons.back2),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: () => Navigator.maybePop(context),
      )
    : null;
