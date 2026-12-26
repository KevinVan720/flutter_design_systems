import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/flap.dart';
import 'theme.dart';

/// A small piece that changes where it stands: a word, an icon, a line of text.
/// When [value] changes, the legend moves on by one place as the strip behind a
/// selector's window does; the width follows. Changed back half way, it goes
/// back the way it came. Under Reduce Motion the size changes at once and the
/// pieces fade for a moment.
///
/// The old piece takes no taps and no focus and isn't read; a control that held
/// the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// ApplianceSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class ApplianceSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const ApplianceSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What is shown; another value is a change.
  final T value;

  /// Builds the piece for a value.
  final RawSwapBuilder<T> builder;

  /// Where the pieces stand while the size moves; null: where the old one
  /// stood, so in a button with room to spare the word keeps its place.
  final AlignmentGeometry? alignment;

  /// This part's style, over [ApplianceThemeData.swapStyle].
  ///
  /// Reads only `motion`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final motion =
        style?.motion ?? theme.swapStyle?.motion ?? theme.motion.slide;
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: motion,
      sizeMotion: motion,
      transitionBuilder: (context, details, child) => ApplianceShown(
        presence: details.presence,
        covered: details.isAhead ? null : () => details.covered,
        from: details.isAhead ? 5 : -5,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<RawSwapBuilder<T>>.has('builder', builder))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}
