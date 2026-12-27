import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'common.dart';
import 'page.dart';

/// The bar at the top of a page: its name, a way back and the page's actions.
///
/// On a page that was opened from another it brings a button back. For a page
/// with a large title that shrinks into the bar take a `SpectrumSliverAppBar`.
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

  /// Its look over [SpectrumThemeData.appBarStyle]: the ground, the name and
  /// the padding.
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

/// How high a page's bar is at least. Not exported.
const double spectrumBarHeight = 56;

/// The button back on a page that can be left; null on one that can't. Not
/// exported.
Widget? spectrumBack(BuildContext context) =>
    ModalRoute.canPopOf(context) ?? false
    ? SpectrumActionButton.icon(
        quiet: true,
        icon: const SpectrumIcon(SpectrumIcons.chevronLeft),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: () => Navigator.maybePop(context),
      )
    : null;
