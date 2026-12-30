import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'groups.dart' show AuroraButtonGroup;
import 'split_button.dart' show AuroraSplitButton;
import 'tooltip.dart' show AuroraTooltip;
import 'common.dart';
import 'link.dart' show auroraLinkFace;

// Whether [key] is drawn out to its own edge, as a key with words is: at the
// bar's end it stands on the page's margin. A sign alone, and words without a
// ground, keep clear room round themselves, which stands in the margin.
bool _reachesItsEdge(Widget key) => switch (key) {
  AuroraButton(:final isDrawnRound) => isDrawnRound,
  AuroraButtonGroup() || AuroraSplitButton() => true,
  AuroraTooltip(:final child) => _reachesItsEdge(child),
  _ => false,
};

/// The bar at the top of a page, with a title and buttons. On a page that was
/// opened from another one it has a back button.
///
/// ```dart
/// AuroraAppBar(
///   title: const Text('Task details'),
///   actions: [
///     AuroraIconButton.plain(
///       icon: const AuroraIcon(AuroraIcons.more),
///       semanticLabel: 'More',
///       onPressed: more,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class AuroraAppBar extends StatelessWidget {
  /// A bar with [title].
  const AuroraAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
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

  /// Its style, over [AuroraThemeData.appBarStyle]: the background, which is
  /// none by default, the title's text and the space around it.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).appBarStyle,
    ], const {});
    final back =
        leading ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? AuroraIconButton.plain(
                icon: const AuroraIcon(AuroraIcons.back),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    return ColoredBox(
      color:
          part.look.backgroundColor ?? part.colors.ground.withValues(alpha: 0),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: part.padding(
            EdgeInsetsDirectional.fromSTEB(
              back == null ? 20 : 10,
              8,
              actions.isNotEmpty && _reachesItsEdge(actions.last) ? 20 : 10,
              8,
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
                          container: true,
                          header: true,
                          child: RawWholeLetters(
                            child: auroraWords(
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
                  const SizedBox(width: 4),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A step of an [AuroraBreadcrumb].
///
/// {@category Navigation}
@immutable
class AuroraCrumb {
  /// A step called [label].
  const AuroraCrumb({required this.label, this.onPressed});

  /// Its label.
  final String label;

  /// Called when pressed; null for the current page.
  final VoidCallback? onPressed;
}

/// Where a page is in an app, as links to the pages above it.
///
/// ```dart
/// AuroraBreadcrumb(
///   crumbs: [
///     AuroraCrumb(label: 'Projects', onPressed: openProjects),
///     const AuroraCrumb(label: 'Field guide'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class AuroraBreadcrumb extends StatelessWidget {
  /// The steps of [crumbs].
  const AuroraBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The steps, the current page last.
  final List<AuroraCrumb> crumbs;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.linkStyle]: the light, the text, the
  /// space around it and the mouse cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).linkStyle];
    final c = AuroraTheme.of(context).colors;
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
                          child: AuroraIcon(
                            AuroraIcons.chevronEnd,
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
    List<AuroraStyle?> layers,
    AuroraCrumb crumb, {
    required bool first,
    required bool last,
  }) {
    Widget words(AuroraPart part, {required bool here}) => Padding(
      padding: part.padding(
        // The first word stands on the edge of what is above and below it.
        EdgeInsetsDirectional.fromSTEB(first ? 1 : 4, 4, 4, 4),
      ),
      child: AuroraWords(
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
        child: words(AuroraPart(context, layers, const {}), here: true),
      );
    }
    return RawButton(
      role: RawButtonRole.link,
      onPressed: crumb.onPressed,
      mouseCursor: AuroraPart.cursor(layers),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        // As much room before the first word as after it, past its edge.
        final before = first ? 3.0 : 0.0;
        final ltr = Directionality.of(context) == TextDirection.ltr;
        return AuroraPressable(
          child: AuroraSurface(
            states: part.states,
            effects: part.effects,
            overhang: EdgeInsets.only(
              left: ltr ? before : 0,
              right: ltr ? 0 : before,
            ),
            face: part.face(auroraLinkFace(part), rim: false),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
