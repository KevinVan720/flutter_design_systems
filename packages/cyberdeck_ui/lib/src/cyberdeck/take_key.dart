import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'theme.dart';

/// What takes the words a field suggests, behind them: the word TAB in a
/// cut frame, or on a phone a block with an arrow.
class CyberdeckTakeKey extends StatelessWidget {
  /// A key that calls [take].
  const CyberdeckTakeKey({super.key, required this.take});

  /// Takes the suggested words.
  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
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
            start: CyberdeckSpacing.small,
          ),
          // No taller than a line of the field.
          child: SizedBox(
            height: 20,
            width: touch ? 36 : null,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: touch ? c.fill : c.surface,
                shape: cyberdeckBorder(theme, RawCorner.extraSmall).copyWith(
                  side: BorderSide(
                    color: touch ? c.fillEdge : c.line,
                    width: theme.stroke,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 6),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? cyberdeckGlyph(
                          context,
                          RawGlyph.forward,
                          size: 14,
                          color: c.onFill,
                        )
                      : Text(
                          'TAB',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.mono.copyWith(
                            fontSize: 11,
                            height: 1.2,
                            color: c.lineText,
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
