import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../format.dart';
import '../../parts/corners.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A number after a text, such as how many messages are new. It isn't shown while [count] is 0.
///
/// ```dart
/// CivicBadge(
///   count: 2,
///   noun: 'update',
///   nouns: 'updates',
///   child: Text('Your applications'),
/// )
/// ```
class CivicBadge extends StatelessWidget {
  /// The number [count] after [child].
  const CivicBadge({
    super.key,
    required this.count,
    required this.noun,
    required this.nouns,
    this.child,
    this.needsAction = false,
    this.maxCount = 99,
    this.style,
  }) : assert(count >= 0 && maxCount > 0);

  /// The number.
  final int count;

  /// What is counted, for a screen reader and the number 1, such as "update".
  final String noun;

  /// What is counted, for a screen reader and any other number, such as "updates".
  final String nouns;

  /// The text before the number; null shows the number alone.
  final Widget? child;

  /// Whether the user has to do something. The number is then on red.
  final bool needsAction;

  /// The largest number shown; above it, "99+".
  final int maxCount;

  /// Its style, over [CivicThemeData.badgeStyle].
  ///
  /// Doesn't use `edge` and `iconSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf(
      [style, t.badgeStyle],
      {if (needsAction) WidgetState.error},
    );
    final said = CivicFormat.plural(context, count, noun, nouns);
    final words = child;
    final figure = Text(
      count > maxCount
          ? '${CivicFormat.count(context, maxCount)}+'
          : CivicFormat.count(context, count),
      textAlign: TextAlign.center,
      style: context.civicText.bodySmall
          .copyWith(
            fontWeight: FontWeight.w700,
            height: 1.25,
            fontFeatures: const [FontFeature.tabularFigures()],
          )
          .merge(so.textStyle)
          .copyWith(
            color:
                so.foregroundColor ?? (needsAction ? t.onDanger : t.background),
          ),
    );
    final plate = count == 0
        ? null
        : DecoratedBox(
            decoration: RawShapeDecoration(
              color:
                  so.backgroundColor ??
                  (needsAction ? t.danger : t.textPrimary),
              shape: civicShape(
                t,
                so,
                RawCorner.extraSmall,
                side: so.side ?? BorderSide.none,
              ),
              shadows: so.shadows,
            ),
            child: ConstrainedBox(
              // An app's size as given, the figure in its middle.
              constraints: civicAsksSize(so)
                  ? civicAskedBox(so, own: const Size(24, 0))
                  : const BoxConstraints(minWidth: 24),
              child: Padding(
                padding:
                    so.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      horizontal: CivicSpacing.s4,
                      vertical: CivicSpacing.s2,
                    ),
                child: civicAsksSize(so)
                    ? Center(widthFactor: 1, heightFactor: 1, child: figure)
                    : figure,
              ),
            ),
          );
    if (words == null) {
      return Semantics(
        label: said,
        excludeSemantics: true,
        child: plate ?? const SizedBox.shrink(),
      );
    }
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s8,
        children: [
          Flexible(child: words),
          if (plate != null)
            Semantics(label: said, excludeSemantics: true, child: plate),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(StringProperty('noun', noun))
      ..add(
        FlagProperty('needsAction', value: needsAction, ifTrue: 'needs action'),
      )
      ..add(IntProperty('maxCount', maxCount, defaultValue: 99))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
