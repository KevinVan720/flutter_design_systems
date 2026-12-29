import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a page or a panel says when it has nothing to show: what happened,
/// and what to do about it.
///
/// The icon stands large over the words, as on WeUI's page of a result.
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
  /// A view that says [title].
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

  /// What happened, in a few words. A screen reader hears it as a heading.
  final Widget title;

  /// More about it.
  final Widget? message;

  /// The icon over it; the [tone]'s own when null, none for a neutral one.
  final Widget? icon;

  /// A picture in place of the icon.
  final Widget? picture;

  /// What it says has happened.
  final WeTone tone;

  /// What can be done, the main one first.
  final List<Widget> actions;

  /// Whether it stands in a small place: a card, a list.
  final bool compact;

  /// Its look over [WeThemeData.statusViewStyle]: the icon's size
  /// and colour, the title's words and the padding.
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
