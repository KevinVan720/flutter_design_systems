import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cap.dart';
import '../theme.dart';

/// What takes the words a field suggests, behind them: a small
/// key marked Tab, or on a phone one with an arrow.
class KeycapTakeKey extends StatelessWidget {
  /// A key that calls [take].
  const KeycapTakeKey({super.key, required this.take});

  /// Takes the suggested words.
  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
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
          padding: const EdgeInsetsDirectional.only(start: KeycapSpacing.small),
          // No taller than a line of the field.
          child: SizedBox(
            height: 22,
            width: touch ? 38 : null,
            child: KeycapCap(
              decoration: keycapKeyDecoration(
                theme,
                touch ? KeycapKind.accent : KeycapKind.alpha,
                const {},
                radius: theme.radius(RawCorner.extraSmall),
              ),
              walls: (side: 1, back: .5, front: 2.5),
              seated: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 7),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? keycapGlyph(context, RawGlyph.forward, size: 14)
                      : Text(
                          'Tab',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.legend.copyWith(
                            fontSize: 11,
                            height: 1.2,
                            color: c.alpha.legend,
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
