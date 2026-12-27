import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'popover.dart';

/// A small sign beside a name, which opens a few words about it.
///
/// ```dart
/// const SpectrumContextualHelp(
///   title: Text('How hours are counted'),
///   message: Text('By the quarter, from the first note of the day.'),
/// )
/// ```
///
/// {@category Overlays}
class SpectrumContextualHelp extends StatelessWidget {
  /// Help that starts with [title].
  const SpectrumContextualHelp({
    super.key,
    required this.title,
    required this.message,
    this.footer,
    this.isInfo = false,
    this.size = SpectrumSize.xs,
    this.semanticLabel,
    this.style,
  });

  /// The title.
  final Widget title;

  /// The words under it.
  final Widget message;

  /// What stands under them: a `SpectrumLink` that leads on.
  final Widget? footer;

  /// Whether the sign is an i, for something to know, and not a question mark.
  final bool isInfo;

  /// How large the sign's button is.
  final SpectrumSize size;

  /// What a screen reader calls the button; "Help" in your words.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.popoverStyle]: the piece and the corner.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => SpectrumPopover(
    semanticLabel: semanticLabel,
    showsArrow: false,
    width: 268,
    padding: const EdgeInsets.all(24),
    style: style,
    builder: (context, anchor) => SpectrumActionButton.icon(
      onPressed: anchor.toggle,
      quiet: true,
      size: size,
      icon: SpectrumIcon(
        isInfo ? SpectrumIcons.infoCircle : SpectrumIcons.helpCircle,
      ),
      semanticLabel:
          semanticLabel ?? RawWidgetsLocalizations.of(context).showMoreLabel,
    ),
    content: (context, _) {
      final type = SpectrumTheme.of(context).textTheme;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: DefaultTextStyle(style: type.heading.xs, child: title),
          ),
          const SizedBox(height: 8),
          DefaultTextStyle(style: type.body.s, child: message),
          if (footer case final end?) ...[
            const SizedBox(height: 16),
            DefaultTextStyle(style: type.body.s, child: end),
          ],
        ],
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isInfo', value: isInfo, ifTrue: 'isInfo'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
