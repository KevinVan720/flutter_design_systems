import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';
import 'end_glyph.dart';

/// What takes the words a field suggests, behind them: the Tab key's cap, or on
/// a phone a small one with an arrow. Plumbing of the fields.
class LedgerTakeKey extends StatelessWidget {
  /// A cap that calls [take].
  const LedgerTakeKey({required this.take, super.key});

  /// Takes the suggested words.
  final VoidCallback take;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<VoidCallback>.has('take', take));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    final corners = ledgerStep(t, RawCorner.small);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: LedgerSpacing.s8),
          // A key's cap, its edge showing under it, no taller than a line.
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.textSecondary,
              borderRadius: corners,
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 1),
              height: 17,
              width: touch ? 32 : null,
              padding: EdgeInsets.symmetric(
                horizontal: touch ? 0 : LedgerSpacing.s6,
              ),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: corners,
                border: Border.all(color: t.border),
              ),
              child: Center(
                widthFactor: touch ? null : 1,
                child: touch
                    ? LedgerRoleGlyph(
                        RawGlyph.forward,
                        LucideIcons.arrowRight,
                        size: 13,
                        color: t.textPrimary,
                      )
                    : Text(
                        'TAB',
                        textScaler: TextScaler.noScaling,
                        style: t.meta.medium
                            .sized(10)
                            .line(12)
                            .colored(t.textPrimary),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
