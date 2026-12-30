import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../parts/timed.dart';
import '../../theme.dart';
import '../button/button.dart';

/// Keeps a list at its end while new rows come in, as in a chat or a log. When
/// the user scrolls up it stays there, and a button leads back to the end.
///
/// ```dart
/// Fluent2FollowEnd(controller: scroll, child: ListView(controller: scroll, children: messages))
/// ```
class Fluent2FollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const Fluent2FollowEnd({
    super.key,
    required this.controller,
    required this.child,
    this.keepInView,
    this.alignment = Alignment.bottomCenter,
    this.newCount = 0,
    this.onFollowingChanged,
    this.semanticLabel,
    this.newLabel,
    this.style,
  });

  /// The scroll controller of [child].
  final ScrollController controller;

  /// A vertical list that uses [controller], with the newest row last.
  final Widget child;

  /// The key of a row that stays in view while the list follows, such as the
  /// last question in a chat, so that a long answer can be read from its start.
  /// When null, the list always follows its end.
  final GlobalKey? keepInView;

  /// Where the button is.
  final AlignmentGeometry alignment;

  /// How many rows are new since the user scrolled up, shown on the button; 0
  /// shows no number.
  final int newCount;

  /// Called with false when the user leaves the end, and with true when the
  /// list follows it again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; one in the app's language when
  /// null.
  final String? semanticLabel;

  /// The text on the button for a number of new rows; one in the app's language
  /// when null.
  final String Function(int count)? newLabel;

  /// Its style, over [Fluent2ComponentThemes.followEnd].
  ///
  /// Uses only `motion` and `padding`, the space around the button.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        context.fluent2Theme.components.followEnd.motion ??
        fluent2Timed(
          context.fluent2Theme.motion.normal,
          context.fluent2Theme.motion.easyEase,
        );
    final inset =
        (style?.padding ?? context.fluent2Theme.components.followEnd.padding)
            ?.resolve(const {}) ??
        EdgeInsets.all(context.fluent2Theme.spacing.m);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion: motion,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned.fill(
            child: Padding(
              padding: inset,
              child: Align(
                alignment: details.alignment,
                child: RawSwap<bool>(
                  value: details.isFollowing,
                  motion: motion,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  transitionBuilder: (context, details, child) =>
                      fluent2FadeThrough(details.presence, child),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? Fluent2IconButton(
                          const Icon(Fluent2Icons.arrowDown),
                          semanticLabel: name,
                          appearance: Fluent2ButtonAppearance.secondary,
                          shape: Fluent2ButtonShape.circular,
                          style: _lifted(context),
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: name,
                          child: Fluent2Button(
                            shape: Fluent2ButtonShape.circular,
                            icon: const Icon(Fluent2Icons.arrowDown),
                            style: _lifted(context),
                            onPressed: details.toEnd,
                            child: Text(
                              newLabel?.call(newCount) ??
                                  words.newCountLabel(newCount),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(
        DiagnosticsProperty<GlobalKey>(
          'keepInView',
          keepInView,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.bottomCenter,
        ),
      )
      ..add(IntProperty('newCount', newCount, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onFollowingChanged',
          onFollowingChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(int count)?>.has(
          'newLabel',
          newLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

// What floats over the page casts `shadow8`, as a floating action button does.
Fluent2Style _lifted(BuildContext context) => Fluent2Style(
  shadows: WidgetStatePropertyAll(context.fluent2Theme.shadows.shadow8),
);
