import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart' show hyperLinkFace;

/// One step of a [HyperBreadcrumb].
///
/// {@category Navigation}
@immutable
class HyperCrumb {
  /// A step that reads [label].
  const HyperCrumb({required this.label, this.onPressed});

  /// Its words.
  final String label;

  /// Goes there; null for the page that is open.
  final VoidCallback? onPressed;
}

/// The way from an app's first page to the one that is open.
///
/// ```dart
/// HyperBreadcrumb(
///   crumbs: [
///     HyperCrumb(label: 'Projects', onPressed: openProjects),
///     const HyperCrumb(label: 'Field guide'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class HyperBreadcrumb extends StatelessWidget {
  /// The way along [crumbs]; the last is the page that is open.
  const HyperBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The steps, the first page first.
  final List<HyperCrumb> crumbs;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.linkStyle]: the feel, the words and the
  /// padding.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).linkStyle];
    final c = HyperTheme.of(context).colors;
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
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: HyperIcon(
                            HyperIcons.chevronEnd,
                            size: 14,
                            color: c.mark,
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
    List<HyperStyle?> layers,
    HyperCrumb crumb, {
    required bool first,
    required bool last,
  }) {
    Widget words(HyperPart part, {required bool here}) => Padding(
      padding: part.padding(
        // The first word stands on the edge of what is above and below it.
        EdgeInsetsDirectional.fromSTEB(first ? 1 : 4, 4, 4, 4),
      ),
      child: HyperWords(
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
        child: words(HyperPart(context, layers, const {}), here: true),
      );
    }
    return RawButton(
      role: RawButtonRole.link,
      onPressed: crumb.onPressed,
      mouseCursor: HyperPart.cursor(layers),
      builder: (context, states, _) {
        final part = HyperPart(context, layers, states);
        return HyperPressable(
          minSize: RawTapTargets.of(context).sizeOn(),
          child: part.surface(
            hyperLinkFace(part),
            rim: false,
            // As far before the first words as after them.
            overhang: !first || part.look.padding(part.direction) != null
                ? EdgeInsets.zero
                : const EdgeInsetsDirectional.only(start: 3)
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
