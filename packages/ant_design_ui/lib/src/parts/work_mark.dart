import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';

/// Where a piece of work stands: what an [AntWorkMark] shows.
///
/// {@category Feedback}
typedef AntWorkState = RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step
/// of a plan. A clock waits; at work a blue arc turns; two bars are a pause, a
/// green check is done, a red cross is failed, and a gold mark needs its
/// reader.
///
/// When [state] changes one sign goes as the other comes. Under Reduce Motion
/// nothing turns and the states fade into each other.
///
/// A screen reader hears the state in words, or [semanticLabel]; beside words
/// that say it already, give an empty one and the mark is silent.
///
/// ```dart
/// const AntWorkMark(state: AntWorkState.working)
/// ```
///
/// {@category Feedback}
class AntWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const AntWorkMark({
    super.key,
    required this.state,
    this.size = 14,
    this.semanticLabel,
    this.style,
  });

  /// Where the work stands.
  final AntWorkState state;

  /// Its side, at the reader's normal text size; it grows with the text.
  final double size;

  /// What a screen reader hears; null: the state in words; empty: nothing.
  final String? semanticLabel;

  /// Its look over [AntThemeData.workMarkStyle]: [AntStyle.iconColor] gives all
  /// its signs one colour.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).workMarkStyle,
    ], const {});
    final c = part.colors;
    final side = MediaQuery.textScalerOf(context).scale(size);
    Widget sign(RawWorkMarkDetails details, AntWorkState at) {
      final (icon, color) = switch (at) {
        AntWorkState.waiting => (
          AntIcons.clockCircleOutlined,
          c.textQuaternary,
        ),
        AntWorkState.working => (AntIcons.loadingOutlined, c.primary.base),
        AntWorkState.paused => (AntIcons.pauseCircleOutlined, c.textTertiary),
        AntWorkState.done => (AntIcons.checkCircleOutlined, c.success.base),
        AntWorkState.failed => (AntIcons.closeCircleOutlined, c.error.base),
        AntWorkState.needsYou => (
          AntIcons.exclamationCircleFilled,
          c.warning.base,
        ),
      };
      // The new sign begins when the old one has all but gone.
      final share = ((details.shareOf(at) - 0.35) / 0.65).clamp(0.0, 1.0);
      if (share == 0) return const SizedBox.shrink();
      final drawn = AntIcon(icon, size: size, color: part.iconInk(color));
      return Opacity(
        opacity: share,
        child: Transform.scale(
          scale: rawReduceMotionOf(context) ? 1 : 0.6 + 0.4 * share,
          child: at == AntWorkState.working
              ? RotationTransition(
                  turns: AlwaysStoppedAnimation(details.turn),
                  child: drawn,
                )
              : drawn,
        ),
      );
    }

    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: part.look.motion ?? antChangeMotion,
      turnTime: const Duration(seconds: 1),
      builder: (context, details) => SizedBox.square(
        dimension: side,
        child: AnimatedBuilder(
          animation: details.repaint,
          builder: (context, _) => Stack(
            alignment: Alignment.center,
            children: [for (final at in AntWorkState.values) sign(details, at)],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntWorkState>('state', state))
      ..add(DoubleProperty('size', size))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
