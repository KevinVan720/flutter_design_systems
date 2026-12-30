import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';
import 'row_layout.dart';
import 'row_place.dart';

/// A row that opens what stands under it.
///
/// Alone it keeps its own state, or takes [expanded] from the app. In an
/// `WeAccordion` it needs a [value], and the accordion says which are
/// open.
///
/// ```dart
/// const WeDisclosure(
///   title: Text('Where to pick it up'),
///   child: Text('At the desk by the door, until six.'),
/// )
/// ```
///
/// {@category Containers}
class WeDisclosure extends StatelessWidget {
  /// A row that says [title] and opens [child].
  const WeDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.trailing,
    this.value,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.enabled = true,
    this.headingLevel,
    this.maintainState = false,
    this.style,
  });

  /// The row's words.
  final Widget title;

  /// What it opens.
  final Widget child;

  /// What stands before the words.
  final Widget? leading;

  /// What stands after them, before the arrow.
  final Widget? trailing;

  /// What the accordion round it calls it.
  final Object? value;

  /// Whether it is open; its own state when null.
  final bool? expanded;

  /// Whether it is open at first, while it keeps its own state.
  final bool initiallyExpanded;

  /// Called with whether it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be used.
  final bool enabled;

  /// The level of the heading its row is, from 1 to 6; none is said when null.
  final int? headingLevel;

  /// Whether what it opens keeps its state while it is closed.
  final bool maintainState;

  /// Its look over [WeThemeData.disclosureStyle]: the row's
  /// ground, the words, the icons, the corner, the padding, which what it opens keeps at the sides, the least size and the cursor.
  final WeStyle? style;

  static const _room = EdgeInsets.symmetric(horizontal: 16, vertical: 16);

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [style, theme.disclosureStyle];
    final room = WePart(context, layers, const {}).padding(_room);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawDisclosure(
      value: value,
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      enabled: enabled,
      heading: true,
      headingLevel: headingLevel,
      maintainState: maintainState,
      motion: rawReduceMotionOf(context)
          ? RawMotion.none
          : const RawMotion.timed(duration: weSlow, curve: weEase, exact: true),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        mouseCursor: WePart.cursor(layers, enabled: details.toggle != null),
        builder: (context, states, _) => WePressable(
          child: _row(context, WePart(context, layers, states), details),
        ),
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, body) => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: body,
          ),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            // Under the row's words.
            (rtl ? room.right : room.left) + (leading == null ? 0 : 40),
            0,
            rtl ? room.left : room.right,
            16,
          ),
          child: DefaultTextStyle(
            style: theme.textTheme.reading.copyWith(
              color: theme.colors.inkMuted,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, WePart part, RawDisclosureDetails details) {
    // In a group it has the corners of its place, and open none at its foot:
    // its body goes on there.
    final place =
        WeRowPlace.maybeOf(context)?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.control);
    final c = part.colors;
    final type = part.type;
    final quiet = part.isDisabled ? c.inkOff : c.inkMuted;
    final least = part.look.minimumSize;
    return part.surface(
      weRowFace(
        part,
        corners: weRowCorners(
          place,
          isFirst: true,
          isLast: !details.isExpanded,
        ),
      ),
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.rowHeight,
        ),
        child: Padding(
          padding: part.padding(_room),
          child: IconTheme.merge(
            data: IconThemeData(color: part.iconInk(c.ink), size: 24),
            child: Row(
              children: [
                Expanded(
                  child: WeRowLayout(
                    lead: leading,
                    words: DefaultTextStyle(
                      style: part.text(type.body, part.ink(c.ink)),
                      child: title,
                    ),
                    end: trailing == null
                        ? null
                        : DefaultTextStyle(
                            style: type.body.copyWith(color: quiet),
                            child: trailing!,
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedBuilder(
                  animation: details.animation,
                  builder: (context, arrow) => Transform.rotate(
                    // Down while it is open.
                    angle:
                        math.pi /
                        2 *
                        details.animation.value *
                        (part.direction == TextDirection.rtl ? -1 : 1),
                    child: arrow,
                  ),
                  child: WeRowArrow(color: c.inkFaint),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(FlagProperty('expanded', value: expanded, ifTrue: 'expanded'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
