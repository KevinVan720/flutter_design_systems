import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';
import 'glyph_slot.dart';

/// The button behind a suggested text that accepts it: "Tab", or an arrow on a
/// phone.
class BrutalTakeKey extends StatelessWidget {
  /// A button that calls [take].
  const BrutalTakeKey({super.key, required this.take});

  /// Accepts the suggested text.
  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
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
          padding: const EdgeInsetsDirectional.only(start: BrutalSpacing.small),
          // No taller than a line of the field.
          child: SizedBox(
            height: 20,
            width: touch ? 36 : null,
            child: BrutalSurface(
              decoration: BrutalSurfaceDecoration(
                fill: touch ? c.foreground : c.surface,
                border: theme.ruleColor,
                foreground: touch ? c.paper : c.foreground,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 6),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? brutalGlyph(context, RawGlyph.forward, size: 14)
                      : Text(
                          'Tab',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.caption.copyWith(
                            fontSize: 11,
                            height: 1.2,
                            letterSpacing: 0,
                          ),
                        ),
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
