import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'common.dart';
import 'page.dart';

/// The bar at the top of a page, with its title, a back button and actions.
///
/// For a large title that shrinks when the page scrolls, use a
/// [SpectrumSliverAppBar].
///
/// ```dart
/// SpectrumAppBar(
///   title: const Text('Harbour film'),
///   actions: [
///     SpectrumActionButton.icon(
///       quiet: true,
///       icon: const SpectrumIcon(SpectrumIcons.more),
///       semanticLabel: 'More',
///       onPressed: more,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class SpectrumAppBar extends StatelessWidget {
  /// A bar with [title].
  const SpectrumAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.maxWidth = spectrumPageWidth,
    this.style,
  });

  /// The title of the page.
  final Widget? title;

  /// Something before the title, instead of the back button.
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// Whether it has a back button when there is a page to go back to.
  final bool automaticallyImplyLeading;

  /// The greatest width of its content, which should be that of the page.
  /// [double.infinity] uses the whole bar.
  final double maxWidth;

  /// Its style, over [SpectrumThemeData.appBarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and `padding`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).appBarStyle,
    ], const {});
    final back =
        leading ?? (automaticallyImplyLeading ? spectrumBack(context) : null);
    final margin = spectrumPageMargin(context);
    final room = part.padding(
      EdgeInsets.symmetric(horizontal: margin, vertical: 8),
    );
    return ColoredBox(
      color: part.look.backgroundColor ?? part.colors.base.withValues(alpha: 0),
      child: SafeArea(
        bottom: false,
        child: Center(
          heightFactor: 1,
          child: Container(
            padding: room,
            constraints: BoxConstraints(
              minHeight: spectrumBarHeight,
              maxWidth: maxWidth + room.horizontal,
            ),
            child: Row(
              children: [
                if (back != null) ...[
                  // The arrow, not the button's box, stands on the page's edge.
                  Transform.translate(
                    offset: Offset(
                      part.direction == TextDirection.ltr ? -8 : 8,
                      0,
                    ),
                    child: back,
                  ),
                ],
                Expanded(
                  child: title == null
                      ? const SizedBox.shrink()
                      : Semantics(
                          container: true,
                          header: true,
                          child: RawWholeLetters(
                            child: DefaultTextStyle(
                              style: part.text(
                                part.type.title.l,
                                part.ink(part.colors.heading),
                              ),
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              child: title!,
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
      ..add(IntProperty('actions', actions.length))
      ..add(
        FlagProperty(
          'automaticallyImplyLeading',
          value: automaticallyImplyLeading,
          ifTrue: 'automaticallyImplyLeading',
        ),
      )
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// The least height of the bar of a page.
const double spectrumBarHeight = 56;

/// The back button of a page; null when there is no page to go back to.
Widget? spectrumBack(BuildContext context) =>
    ModalRoute.canPopOf(context) ?? false
    ? SpectrumActionButton.icon(
        quiet: true,
        icon: const SpectrumIcon(SpectrumIcons.chevronLeft),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: () => Navigator.maybePop(context),
      )
    : null;
