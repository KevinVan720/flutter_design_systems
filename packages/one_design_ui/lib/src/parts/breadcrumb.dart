import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart' show oneLinkFace;

/// One step of a [OneBreadcrumb].
///
/// {@category Navigation}
@immutable
class OneCrumb {
  /// A step that reads [label].
  const OneCrumb({required this.label, this.onPressed});

  /// Its words.
  final String label;

  /// Goes there; null for the page that is open.
  final VoidCallback? onPressed;
}

/// The way from an app's first page to the one that is open.
///
/// ```dart
/// OneBreadcrumb(
///   crumbs: [
///     OneCrumb(label: 'Projects', onPressed: openProjects),
///     const OneCrumb(label: 'Field guide'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class OneBreadcrumb extends StatelessWidget {
  /// The way along [crumbs]; the last is the page that is open.
  const OneBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The steps, the first page first.
  final List<OneCrumb> crumbs;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its look over [OneThemeData.linkStyle]: the feel, the words and the
  /// padding.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).linkStyle];
    final c = OneTheme.of(context).colors;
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
                          child: OneIcon(
                            OneIcons.chevronEnd,
                            size: 14,
                            color: c.inkMuted,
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
    List<OneStyle?> layers,
    OneCrumb crumb, {
    required bool first,
    required bool last,
  }) {
    Widget words(OnePart part, {required bool here}) => Padding(
      padding: part.padding(
        // The first word stands on the edge of what is above and below it.
        EdgeInsetsDirectional.fromSTEB(first ? 1 : 4, 4, 4, 4),
      ),
      child: OneWords(
        style: part.text(
          part.theme.textTheme.control,
          part.ink(here ? part.colors.ink : part.colors.inkMuted),
        ),
        child: Text(crumb.label),
      ),
    );
    if (last || crumb.onPressed == null) {
      return Semantics(
        selected: last,
        child: words(OnePart(context, layers, const {}), here: true),
      );
    }
    return RawButton(
      role: RawButtonRole.link,
      onPressed: crumb.onPressed,
      mouseCursor: OnePart.cursor(layers),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        return OnePressable(
          child: OneSurface(
            states: part.states,
            feel: part.feel,
            face: part.face(oneLinkFace(part), rim: false),
            // As much room before the first word as before the others.
            overhang: first
                ? const EdgeInsetsDirectional.only(start: 3)
                      .resolve(part.direction)
                : EdgeInsets.zero,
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
