import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../tokens.dart';
import '../parts/words.dart';
import '../component_themes.dart' show RetroDesktopStyle;
import '../parts/face.dart' show retroDesktopPartStyled;

/// What is shown in a window that has nothing in it yet.
///
/// [RetroDesktopEmptyState] is the same with a button.
///
/// ```dart
/// RetroDesktopEmpty(title: Text('Nothing here yet'), body: Text('Notes you file here show up in this window.'))
/// ```
class RetroDesktopEmpty extends StatelessWidget {
  /// A view that says [title].
  const RetroDesktopEmpty({
    super.key,
    this.style,
    required this.title,
    required this.body,
    this.art,
  });

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget body;

  /// A picture above the title.
  final Widget? art;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).statusTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RetroDesktopSpacing.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (art != null) ...[
            art!,
            const SizedBox(height: RetroDesktopSpacing.s8),
          ],
          RetroDesktopSlotText(
            title,
            textAlign: TextAlign.center,
            style: t.textTheme.small,
          ),
          const SizedBox(height: RetroDesktopSpacing.s4),
          RetroDesktopSlotText(
            body,
            textAlign: TextAlign.center,
            style: t.textTheme.note,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(StringProperty('body', retroDesktopPlainText(body)));
  }
}
