import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../theme.dart';
import '../tokens.dart';
import 'face.dart';

/// What takes the words a field suggests, behind them: a key cap
/// with the Tab key's name, or on a phone a small button with an arrow.
class RetroDesktopTakeKey extends StatelessWidget {
  /// A key that calls [take].
  const RetroDesktopTakeKey({super.key, required this.take});

  /// Takes the suggested words.
  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = RetroDesktopTheme.of(context);
    final c = theme.colors;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: RetroDesktopSpacing.s8,
          ),
          // No taller than a line of the field.
          child: SizedBox(
            height: 16,
            width: touch ? 32 : null,
            child: retroDesktopSurface(
              states: const {},
              scale: RetroDesktopSurfaceScale.mark,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [c.platinumLight, c.platinum],
              ),
              component: theme.buttonTheme.over(
                RetroDesktopStyle(
                  foregroundColor: WidgetStatePropertyAll(c.text),
                  iconSize: const WidgetStatePropertyAll(12),
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: touch ? 0 : RetroDesktopSpacing.s6,
              ),
              child: Center(
                widthFactor: touch ? null : 1,
                child: touch
                    ? const RetroDesktopGlyph(RawGlyph.forward)
                    : Text(
                        'Tab',
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme
                            .mono(11, 12, weight: FontWeight.w600)
                            .copyWith(color: c.text),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<VoidCallback>.has('take', take));
  }
}
