import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'popover.dart';

/// A small button beside something that opens an explanation of it.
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
  /// A button that explains [title].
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

  /// The title of the explanation.
  final Widget title;

  /// The explanation.
  final Widget message;

  /// Something below the explanation, such as a [SpectrumLink].
  final Widget? footer;

  /// Whether the icon is an "i" instead of a question mark.
  final bool isInfo;

  /// The size of the button.
  final SpectrumSize size;

  /// The name of the button for a screen reader; "Show more" in the app's
  /// language when null.
  final String? semanticLabel;

  /// The style of the box with the explanation, over
  /// [SpectrumThemeData.popoverStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => SpectrumPopover(
    semanticLabel: semanticLabel,
    showArrow: false,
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
