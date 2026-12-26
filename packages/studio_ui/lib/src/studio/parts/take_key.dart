import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';
import '../surface.dart';
import '../theme.dart';

/// What takes the words a field suggests, behind them: a small key with the Tab
/// key's name, or on a phone an arrow.
class StudioTakeKey extends StatelessWidget {
  /// A key that calls [take].
  const StudioTakeKey({super.key, required this.take});

  /// Takes the suggested words.
  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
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
          padding: const EdgeInsetsDirectional.only(start: StudioSpacing.small),
          // No taller than a line of the field.
          child: SizedBox(
            height: 18,
            width: touch ? 34 : null,
            child: StudioSurface(
              decoration: c.keyDecoration.copyWith(radius: theme.radiusCap),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 6),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? StudioGlyph(RawGlyph.forward, size: 14, color: c.onKey)
                      : Text(
                          'Tab',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.caption.copyWith(
                            color: c.onKey,
                            fontSize: 11,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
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
