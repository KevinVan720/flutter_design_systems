import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/cap_center.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';

import '../marks/marks.dart' show LedgerTag;
import '../../style.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// A round avatar with a person's initials.
///
/// ```dart
/// LedgerAvatar(initials: 'MH', semanticLabel: 'Profile and settings', onTap: () {})
/// ```
class LedgerAvatar extends StatelessWidget {
  /// The avatar of [initials].
  const LedgerAvatar({
    required this.initials,
    this.semanticLabel,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.tapAlignment = AlignmentDirectional.center,
    this.maxTextScale = LedgerTag.textScale,
    this.style,
    super.key,
  });

  /// One or two letters.
  final String initials;

  /// The most it grows with the device's text size, as a multiple; null has no limit.
  final double? maxTextScale;

  /// Where the avatar is in the area that can be pressed, when that is larger.
  final AlignmentDirectional tapAlignment;

  /// The name for a screen reader; null reads the initials.
  final String? semanticLabel;

  /// Called when pressed; null makes it only a picture.
  final VoidCallback? onTap;

  /// {@template ledger.focusNode}
  /// The focus node; null creates one.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template ledger.autofocus}
  /// Whether it takes the focus when it first appears.
  /// {@endtemplate}
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.avatar].
  ///
  /// Doesn't use `iconSize`. Also uses `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(
        DiagnosticsProperty<AlignmentDirectional>('tapAlignment', tapAlignment),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DoubleProperty(
          'maxTextScale',
          maxTextScale,
          defaultValue: LedgerTag.textScale,
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // With a larger text the disc and its letters grow with the words, to
    // [maxTextScale] at most.
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: maxTextScale ?? double.infinity);
    final so = LedgerStyleOf([style, t.components.avatar], const {});
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: t.onAvatar,
        decoration: BoxDecoration(shape: BoxShape.circle, color: t.avatar),
      ),
    );
    final side = LedgerChromeMetrics.avatar * scaler.scale(1);
    final disc = Container(
      constraints: so.sized(BoxConstraints.tight(Size.square(side))),
      padding: so.padding(Directionality.of(context)),
      alignment: Alignment.center,
      decoration: face.decoration,
      // Its capitals on the disc's middle, as every face's label stands.
      child: ledgerCapCenter(
        t.initials,
        Text(
          initials,
          maxLines: 1,
          softWrap: false,
          textScaler: scaler,
          style: so.textStyleIn(t.initials, face.foregroundColor),
        ),
      ),
    );
    if (onTap == null) {
      return Semantics(
        label: semanticLabel ?? initials,
        excludeSemantics: true,
        child: disc,
      );
    }
    return RawTapTargetPadding(
      alignment: tapAlignment,
      minSize: so.tapTargetSize,
      child: LedgerPressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onTap: onTap,
        semanticLabel: semanticLabel ?? initials,
        borderRadius: ledgerOwnRadius(
          t,
          so,
          RawCorner.full,
          BorderRadius.circular(LedgerChromeMetrics.avatar / 2),
        ),
        child: disc,
      ),
    );
  }
}
