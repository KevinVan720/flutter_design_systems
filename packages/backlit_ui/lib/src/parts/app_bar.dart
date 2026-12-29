import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'groups.dart' show BacklitButtonGroup;
import 'split_button.dart' show BacklitSplitButton;
import 'tooltip.dart' show BacklitTooltip;
import 'common.dart';
import 'link.dart' show backlitLinkFace;

// Whether [key] is drawn out to its own edge, as a key with words is: at the
// bar's end it stands on the page's margin. A sign alone, and words without a
// ground, keep clear room round themselves, which stands in the margin.
bool _reachesItsEdge(Widget key) => switch (key) {
  BacklitButton(:final isDrawnRound) => isDrawnRound,
  BacklitButtonGroup() || BacklitSplitButton() => true,
  BacklitTooltip(:final child) => _reachesItsEdge(child),
  _ => false,
};

/// The bar at the top of a page: its name, a way back and the page's actions.
///
/// It lies on the page without a face of its own. On a page that was opened
/// from another it brings a button back.
///
/// ```dart
/// BacklitAppBar(
///   title: const Text('Task details'),
///   actions: [
///     BacklitIconButton.plain(
///       icon: const BacklitIcon(BacklitIcons.more),
///       semanticLabel: 'More',
///       onPressed: more,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class BacklitAppBar extends StatelessWidget {
  /// A bar with [title].
  const BacklitAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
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

  /// Its look over [BacklitThemeData.appBarStyle]: the face, none unless it is
  /// given, the title's words and the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).appBarStyle,
    ], const {});
    final back =
        leading ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? BacklitIconButton.plain(
                icon: const BacklitIcon(BacklitIcons.back),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    return ColoredBox(
      color: part.look.backgroundColor ?? part.colors.wall.withValues(alpha: 0),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: part.padding(
            EdgeInsetsDirectional.fromSTEB(
              back == null ? 22 : 12,
              10,
              actions.isNotEmpty && _reachesItsEdge(actions.last) ? 22 : 12,
              10,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.height),
            child: Row(
              children: [
                if (back != null) ...[back, const SizedBox(width: 8)],
                Expanded(
                  child: title == null
                      ? const SizedBox.shrink()
                      : Semantics(
                          header: true,
                          child: RawWholeLetters(
                            child: backlitWords(
                              title!,
                              style: part.text(
                                part.theme.textTheme.title,
                                part.ink(part.colors.ink),
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ),
                ),
                for (final action in actions) ...[
                  const SizedBox(width: 6),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// One step of a [BacklitBreadcrumb].
///
/// {@category Navigation}
@immutable
class BacklitCrumb {
  /// A step that reads [label].
  const BacklitCrumb({required this.label, this.onPressed});

  /// Its words.
  final String label;

  /// Goes there; null for the page that is open.
  final VoidCallback? onPressed;
}

/// The way from an app's first page to the one that is open.
///
/// ```dart
/// BacklitBreadcrumb(
///   crumbs: [
///     BacklitCrumb(label: 'Projects', onPressed: openProjects),
///     const BacklitCrumb(label: 'Field guide'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class BacklitBreadcrumb extends StatelessWidget {
  /// The way along [crumbs]; the last is the page that is open.
  const BacklitBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The steps, the first page first.
  final List<BacklitCrumb> crumbs;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.linkStyle]: the light, the words and the
  /// padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).linkStyle];
    final c = BacklitTheme.of(context).colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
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
                    child: ExcludeSemantics(
                      child: BacklitIcon(
                        BacklitIcons.chevronEnd,
                        size: 15,
                        color: c.inkFaint,
                      ),
                    ),
                  ),
                Flexible(
                  child: _crumb(
                    context,
                    layers,
                    crumb,
                    last: index == crumbs.length - 1,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _crumb(
    BuildContext context,
    List<BacklitStyle?> layers,
    BacklitCrumb crumb, {
    required bool last,
  }) {
    Widget words(BacklitPart part, {required bool here}) => Padding(
      padding: part.padding(
        const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      ),
      child: BacklitWords(
        style: part.text(
          part.theme.textTheme.label,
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
        child: words(BacklitPart(context, layers, const {}), here: true),
      );
    }
    return RawButton(
      role: RawButtonRole.link,
      onPressed: crumb.onPressed,
      mouseCursor: BacklitPart.cursor(layers),
      builder: (context, states, _) {
        final part = BacklitPart(context, layers, states);
        return BacklitPressable(
          child: part.surface(
            backlitLinkFace(part),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
