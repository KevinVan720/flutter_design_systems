import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material.dart';
import '../theme.dart';
import 'glyphs.dart';

/// The button that takes a suggested text: a Tab key, or an arrow on a phone.
class ApplianceTakeKey extends StatelessWidget {
  /// A button that calls [take].
  const ApplianceTakeKey({super.key, required this.take});

  /// Takes the suggested text.
  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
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
            start: ApplianceSpacing.small,
          ),
          // No taller than a line of the field.
          child: SizedBox(
            height: 20,
            width: touch ? 36 : null,
            child: ApplianceSurface(
              decoration: ApplianceSurfaceDecoration.key(c, radius: 5),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 7),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? applianceGlyph(
                          context,
                          RawGlyph.forward,
                          size: 14,
                          color: c.signalText,
                        )
                      : Text(
                          'Tab',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.legend.copyWith(
                            fontSize: 11,
                            height: 1.2,
                            color: c.textMuted,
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
