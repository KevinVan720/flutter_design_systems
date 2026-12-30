import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A page or a panel without content: it says why, and what the user can do.
///
/// ```dart
/// WeStatusView(
///   icon: const WeIcon(WeIcons.folder),
///   title: const Text('No projects yet'),
///   message: const Text('Start one, or bring one in from a file.'),
///   actions: [
///     WeButton.primary(onPressed: start, child: const Text('New project')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class WeStatusView extends StatelessWidget {
  /// A view with [title].
  const WeStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.picture,
    this.tone = WeTone.neutral,
    this.actions = const [],
    this.compact = false,
    this.style,
  });

  /// The title.
  final Widget title;

  /// A text below the title.
  final Widget? message;

  /// The icon; that of the [tone] when null.
  final Widget? icon;

  /// A picture instead of the icon.
  final Widget? picture;

  /// Whether it is a success, an error or something else.
  final WeTone tone;

  /// The buttons, in order.
  final List<Widget> actions;

  /// Whether it is smaller, such as for a card.
  final bool compact;

  /// Its style, over [WeThemeData.statusViewStyle]. `foregroundColor` and
  /// `textStyle` are for the title.
  ///
  /// Uses only these, `iconColor`, `iconSize` and `padding`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).statusViewStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final own = switch (tone) {
      WeTone.neutral => null,
      WeTone.info => WeIcons.infoFilled,
      WeTone.success => WeIcons.done2Filled,
      WeTone.warning => WeIcons.infoFilled,
      WeTone.danger => WeIcons.errorFilled,
    };
    final glyph = icon ?? (own == null ? null : WeIcon(own));
    final more = message;
    // A node of its own: heard with what is round it, its words would change
    // the group that holds them, and on the web a search field in that group
    // would lose the keyboard as they come.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: part.padding(EdgeInsets.all(compact ? 16 : 32)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (picture ??
                        (glyph == null
                            ? null
                            : IconTheme.merge(
                                data: IconThemeData(
                                  size:
                                      part.look.iconSize ?? (compact ? 40 : 64),
                                  applyTextScaling: false,
                                  color: part.iconInk(
                                    tone == WeTone.neutral
                                        ? c.inkFaint
                                        : tone.of(c),
                                  ),
                                ),
                                child: glyph,
                              ))
                    case final sign?) ...[
                  sign,
                  SizedBox(height: compact ? 12 : 32),
                ],
                Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: part.text(
                      compact
                          ? type.title
                          : type.headline.copyWith(height: 1.6),
                      part.ink(c.ink),
                    ),
                    textAlign: TextAlign.center,
                    child: title,
                  ),
                ),
                if (more != null) ...[
                  SizedBox(height: compact ? 4 : 16),
                  DefaultTextStyle(
                    style: compact ? type.secondary : type.reading,
                    textAlign: TextAlign.center,
                    child: more,
                  ),
                ],
                if (actions.isNotEmpty) ...[
                  SizedBox(height: compact ? 16 : 32),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 16,
                    children: actions,
                  ),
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
      ..add(EnumProperty<WeTone>('tone', tone))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
