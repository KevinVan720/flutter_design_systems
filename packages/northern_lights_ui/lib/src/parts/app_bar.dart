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

/// The bar at the top of a page: its name, a way back and the page's actions.
///
/// It lies on the page without a face of its own. On a page that was opened
/// from another it brings a button back.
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

  /// The page's name.
  final Widget? title;

  /// What stands before it, in place of the button back.
  final Widget? leading;

  /// Buttons at its end.
  final List<Widget> actions;

  /// Whether a page that can be left gets a button back.
  final bool automaticallyImplyLeading;

  /// Its look over [AuroraThemeData.appBarStyle]: the face, none unless it is
  /// given, the title's words and the padding.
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

/// One step of an [AuroraBreadcrumb].
///
/// {@category Navigation}
@immutable
class AuroraCrumb {
  /// A step that reads [label].
  const AuroraCrumb({required this.label, this.onPressed});

  /// Its words.
  final String label;

  /// Goes there; null for the page that is open.
  final VoidCallback? onPressed;
}

/// The way from an app's first page to the one that is open.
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
  /// The way along [crumbs]; the last is the page that is open.
  const AuroraBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The steps, the first page first.
  final List<AuroraCrumb> crumbs;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its look over [AuroraThemeData.linkStyle]: the light, the words and the
  /// padding.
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
