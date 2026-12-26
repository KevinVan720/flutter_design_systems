import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../parts/timed.dart';
import '../../theme.dart';
import '../button/button.dart';

/// A list that stays at its newest row while rows come in: a chat, a log, a
/// live feed. Once its reader scrolls away or selects text it stays where it
/// is, and a round button at its foot leads back, with a count of what is new.
///
/// It wraps a scroll view on [controller] whose newest row is its last. A
/// screen reader hears the button's name and the count. Under Reduce Motion
/// the list is at its new end at once.
///
/// ```dart
/// Fluent2FollowEnd(controller: scroll, child: ListView(controller: scroll, children: messages))
/// ```
class Fluent2FollowEnd extends StatelessWidget {
  /// Keeps [child], scrolled by [controller], at its end.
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

  /// The scroll view's own controller.
  final ScrollController controller;

  /// Any vertical scroll view on [controller], its newest row last.
  final Widget child;

  /// The key of the row that following doesn't push out of the view, the last
  /// question of a chat: a long answer is then read from its start. The next
  /// question's key follows anew. Null: the list always follows its end, as a
  /// log or a feed does.
  final GlobalKey? keepInView;

  /// Where the button stands over the list; its distance to the edges stays the
  /// same. At [AlignmentDirectional.bottomEnd] it leaves the middle free, for
  /// rows with buttons of their own.
  final AlignmentGeometry alignment;

  /// How many rows came since the reader let go of the end
  /// ([onFollowingChanged]); 0 shows no count.
  final int newCount;

  /// Told when the list lets go of its end, and when it follows again.
  final ValueChanged<bool>? onFollowingChanged;

  /// What a screen reader calls the button; null:
  /// `RawWidgetsLocalizations.followEndLabel`, in the reader's language.
  final String? semanticLabel;

  /// The words on the button for a count of new rows; null:
  /// `RawWidgetsLocalizations.newCountLabel`.
  final String Function(int count)? newLabel;

  /// This part's style, over [Fluent2ComponentThemes.followEnd].
  ///
  /// Reads only `motion` and `padding`: the button's distance to the edges, for
  /// a page whose column stands further in than this part's own.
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
