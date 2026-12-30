import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/focus_frame.dart';
import '../../parts/link_face.dart';
import '../../parts/link_target.dart';
import '../../parts/option.dart';
import '../../parts/spring.dart';
import '../../theme.dart';

/// A card with a [title] and its content.
///
/// With [onPressed] the whole card is a link or a button, so don't put other
/// buttons into it.
///
/// ```dart
/// CivicCard(
///   title: Text('Resident permit, Zone B'),
///   url: Uri.parse('/permits/BRM-4821-K'),
///   onPressed: () {},
///   child: Text('Runs out on 3 November 2027.'),
/// )
/// ```
class CivicCard extends StatelessWidget {
  /// A card with [child].
  const CivicCard({
    super.key,
    required this.child,
    this.title,
    this.onPressed,
    this.url,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : assert(
         onPressed == null || title != null || semanticLabel != null,
         'A card that is a link needs words for it: a title or a '
         'semanticLabel.',
       );

  /// The title.
  final Widget? title;

  /// The content below the title.
  final Widget child;

  /// Called when pressed; when null, a press opens [url]. Without both it can't
  /// be pressed.
  ///
  /// The title looks like a link only when this is set.
  final VoidCallback? onPressed;

  /// The address it goes to, which makes it a link for the browser and a screen
  /// reader; without one it is a button.
  final Uri? url;

  /// The name for a screen reader; [title] when null.
  final String? semanticLabel;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.statesController}
  final WidgetStatesController? statesController;

  /// Its style, over [CivicThemeData.cardStyle].
  ///
  /// Doesn't use `foreground`, `edge`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `iconSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final go = onPressed;
    final address = url;
    if (go == null && address == null) return _face(context, const {});
    Widget card(VoidCallback? press, {required bool link}) => RawButton(
      onPressed: press,
      focusNode: focusNode,
      statesController: statesController,
      role: link ? RawButtonRole.link : RawButtonRole.button,
      semanticLabel: semanticLabel ?? civicTextOf(title),
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => _face(context, states),
    );
    if (address == null) return card(go, link: false);
    return CivicLinkTarget(
      url: address,
      onPressed: go,
      builder: (context, press) => card(press, link: true),
    );
  }

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.cardStyle], states);
    final link = onPressed != null || url != null;
    // A bordered card (the style's side) stands on its edge, not its fill.
    final shape = civicShape(
      t,
      so,
      RawCorner.medium,
      side: so.side ?? BorderSide.none,
    );
    final wash = !link
        ? 0.0
        : states.contains(WidgetState.pressed)
        ? 1.0
        : states.contains(WidgetState.hovered)
        ? 0.5
        : 0.0;
    final head = title;
    final words = head == null
        ? null
        : link
        ? CivicLinkText(
            states: states,
            textStyle: text.headingS.merge(so.textStyle),
            child: head,
          )
        : Semantics(
            header: true,
            child: civicText(
              head,
              text.headingS.copyWith(color: t.textPrimary).merge(so.textStyle),
            ),
          );
    final face = CivicSpringValue(
      value: wash,
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, w, _) => DecoratedBox(
        decoration: RawShapeDecoration(
          // A pointer greys the face toward the ground it stands on.
          color: Color.lerp(
            so.backgroundColor ?? t.background,
            t.surface,
            0.6 * w,
          ),
          shape: shape,
          shadows: so.shadows,
        ),
        child: CivicCardScope(
          child: Padding(
            padding:
                so.padding(Directionality.of(context)) ??
                const EdgeInsets.all(CivicSpacing.s16),
            child: DefaultTextStyle.merge(
              style: text.body.copyWith(color: t.textPrimary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: CivicSpacing.s8,
                children: [?words, child],
              ),
            ),
          ),
        ),
      ),
    );
    if (!link || head != null) return face;
    // No title to lay on the plate.
    return CivicFocusFrame(
      shown: states.contains(WidgetState.focused),
      shape: shape,
      child: face,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Uri>('url', url, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
