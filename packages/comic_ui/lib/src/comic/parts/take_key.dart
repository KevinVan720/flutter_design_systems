import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../knobs.dart' show ComicSpace;
import '../theme.dart';
import 'glyph.dart';

/// What takes the words a field suggests, behind them: the word Tab in a
/// small box, or on a phone a lamp with an arrow.
class ComicTakeKey extends StatelessWidget {
  /// A key that calls [take].
  const ComicTakeKey({super.key, required this.take});

  /// Takes the suggested words.
  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = ComicTheme.of(context);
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
          padding: const EdgeInsetsDirectional.only(start: ComicSpace.close),
          // No taller than a line of the field.
          child: SizedBox(
            height: 20,
            width: touch ? 36 : null,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: touch ? c.caption : c.card,
                shape: theme.shapes.small.copyWith(
                  side: BorderSide(
                    color: c.darkModeLine,
                    width: theme.borderWidth(2),
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 6),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? ComicGlyph(
                          RawGlyph.forward,
                          size: 14,
                          color: c.onCaption,
                        )
                      : Text(
                          'Tab',
                          textScaler: TextScaler.noScaling,
                          style: theme.type.text(
                            11,
                            1.2,
                            weight: FontWeight.w800,
                            color: c.text,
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
