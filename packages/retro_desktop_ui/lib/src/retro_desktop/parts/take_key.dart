import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../theme.dart';
import '../tokens.dart';
import 'face.dart';

/// The button behind a suggested text that takes it: the name of the Tab key,
/// or an arrow on a phone.
class RetroDesktopTakeKey extends StatelessWidget {
  /// A button that calls [take].
  const RetroDesktopTakeKey({super.key, required this.take});

  /// Takes the suggested text.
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
