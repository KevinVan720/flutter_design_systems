import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/metrics.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'modal.dart';

/// A card with a title, a content and actions.
///
/// With [onPressed] the whole card is a button.
///
/// ```dart
/// AntCard(
///   title: const Text('Harbour film'),
///   extra: AntButton(
///     type: AntButtonType.link,
///     onPressed: open,
///     child: const Text('Open'),
///   ),
///   child: const Text('Six minutes, for the museum'),
/// )
/// ```
///
/// {@category Containers}
class AntCard extends StatelessWidget {
  /// A card with [child] as its content.
  const AntCard({
    super.key,
    this.title,
    this.extra,
    this.cover,
    this.actions = const [],
    this.size = AntSize.middle,
    this.bordered = true,
    this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
    this.child,
  });

  /// The title.
  final Widget? title;

  /// What is at the end of the title's line, such as a link.
  final Widget? extra;

  /// A picture over the whole width.
  final Widget? cover;

  /// The actions at the bottom.
  final List<Widget> actions;

  /// The size; on a desktop, [AntSize.small] has less space inside.
  final AntSize size;

  /// Whether it has a border on a desktop; without one, it has a faint shadow,
  /// for a card on a grey page.
  final bool bordered;

  /// Called when pressed; null when the card can't be opened.
  final VoidCallback? onPressed;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node of a card that can be pressed; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [AntThemeData.cardStyle]. `textStyle` is for the title.
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final AntStyle? style;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).cardStyle];
    final press = onPressed;
    if (press == null) {
      return Semantics(
        container: true,
        explicitChildNodes: semanticLabel != null,
        label: semanticLabel,
        child: _face(AntPart(context, layers, const {}, size: size)),
      );
    }
    return RawButton(
      onPressed: press,
      semanticLabel: semanticLabel,
      // What can be pressed on it is reached apart from it.
      mergeSemantics: extra == null && actions.isEmpty,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: AntPart.cursor(layers),
      builder: (context, states, _) =>
          _face(AntPart(context, layers, states, size: size)),
    );
  }

  Widget _face(AntPart part) {
    final c = part.colors;
    final lifted = part.isHovered && onPressed != null;
    final phone = part.isMobile;
    final face = AntFace(
      fill: c.container,
      line: !bordered || phone
          ? null
          : c.borderSecondary.withValues(alpha: lifted ? 0 : null),
      radius: part.corners.lg,
      shadows: phone
          ? const []
          : lifted
          ? AntElevation.card.shadows(isDark: c.isDark)
          : bordered
          ? const []
          : AntElevation.low.shadows(isDark: c.isDark),
      veil: phone && part.isPressed ? antVeil : null,
    );
    return part.surface(
      face,
      child: RawClipRRect(
        borderRadius: part.cornersOf(face),
        child: phone ? _phone(part) : _wide(part, face.line == null ? 0 : 1),
      ),
    );
  }

  Widget _name(AntPart part, TextStyle style) => Semantics(
    header: true,
    child: DefaultTextStyle(
      style: part.text(style, part.ink(part.colors.text)),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: title!,
    ),
  );

  // With [edge], the room its line takes; a picture covers that.
  Widget _wide(AntPart part, double edge) {
    final c = part.colors;
    final small = size == AntSize.small;
    final type = part.type;
    final room = small ? 12.0 : part.metrics.lg;
    final heading = small
        ? type.base.copyWith(fontWeight: FontWeight.w600)
        : type.heading5;
    final headHeight =
        heading.fontSize! * heading.height! +
        part.metrics.xs * 2 +
        (small ? 0 : part.metrics.base);
    final body = child;
    final head = title != null || extra != null;
    final rest = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?cover,
        if (body != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: edge),
            child: Padding(
              padding: part.padding(EdgeInsets.all(room)),
              child: DefaultTextStyle.merge(
                style: type.base.copyWith(color: part.look.foregroundColor),
                child: body,
              ),
            ),
          ),
        if (actions.isNotEmpty) _actions(part),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head) ...[
          SizedBox(height: edge),
          ConstrainedBox(
            // The line under it lies on what follows.
            constraints: BoxConstraints(minHeight: headHeight - 1),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: room + edge),
              child: Row(
                children: [
                  Expanded(
                    child: title == null
                        ? const SizedBox.shrink()
                        : _name(part, heading),
                  ),
                  if (extra case final extra?) ...[
                    SizedBox(width: part.metrics.xs),
                    DefaultTextStyle.merge(style: type.base, child: extra),
                  ],
                ],
              ),
            ),
          ),
          if (body != null || cover != null || actions.isNotEmpty)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.borderSecondary)),
              ),
              child: rest,
            ),
        ] else ...[
          if (cover == null) SizedBox(height: edge),
          rest,
        ],
        SizedBox(height: edge),
      ],
    );
  }

  Widget _actions(AntPart part) {
    final c = part.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.borderSecondary)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: part.metrics.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 24),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, action) in actions.indexed) ...[
                  if (i > 0)
                    AntHairline(
                      color: c.borderSecondary,
                      direction: Axis.vertical,
                    ),
                  Expanded(
                    child: Center(
                      child: IconTheme.merge(
                        data: IconThemeData(color: c.textTertiary),
                        child: action,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _phone(AntPart part) {
    final c = part.colors;
    final type = part.type;
    final body = child;
    final head = title != null || extra != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?cover,
        if (head)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: title == null
                      ? const SizedBox.shrink()
                      : _name(part, type.heading5),
                ),
                if (extra case final extra?)
                  DefaultTextStyle.merge(
                    style: type.small.copyWith(height: antOwnLine),
                    child: extra,
                  ),
              ],
            ),
          ),
        if (head && (body != null || actions.isNotEmpty))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: AntThinLine(color: c.border),
          ),
        if (body != null)
          Padding(
            padding: part.padding(const EdgeInsets.all(12)),
            child: DefaultTextStyle.merge(
              style: type.small.copyWith(
                color: part.look.foregroundColor,
                height: antOwnLine,
              ),
              child: body,
            ),
          ),
        if (actions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: actions,
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntSize>('size', size))
      ..add(FlagProperty('bordered', value: bordered, ifFalse: 'no line'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
