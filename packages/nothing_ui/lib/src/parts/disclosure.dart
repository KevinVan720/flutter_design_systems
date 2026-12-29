import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';
import 'row_layout.dart';
import 'row_place.dart';

/// A row that opens what stands under it.
///
/// Alone it keeps its own state, or takes [expanded] from the app. In an
/// `NothingAccordion` it needs a [value], and the accordion says which are
/// open.
///
/// ```dart
/// const NothingDisclosure(
///   title: Text('Where to pick it up'),
///   child: Text('At the desk by the door, until six.'),
/// )
/// ```
///
/// {@category Containers}
class NothingDisclosure extends StatelessWidget {
  /// A row that says [title] and opens [child].
  const NothingDisclosure({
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

  /// Its look over [NothingThemeData.disclosureStyle]: the row's face, the words, the icons, the corner, the padding,
  /// which what it opens keeps at the sides, the least size and the cursor.
  final NothingStyle? style;

  static const _room = EdgeInsets.symmetric(horizontal: 16, vertical: 7);

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final layers = [style, theme.disclosureStyle];
    final room = NothingPart(context, layers, const {}).padding(_room);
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
          : const RawMotion.timed(
              duration: Duration(milliseconds: 220),
              curve: Cubic(0.2, 0.7, 0.2, 1),
            ),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        mouseCursor: NothingPart.cursor(
          layers,
          enabled: details.toggle != null,
        ),
        builder: (context, states, _) => NothingPressable(
          child: _row(context, NothingPart(context, layers, states), details),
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
            (rtl ? room.right : room.left) + (leading == null ? 0 : 30),
            2,
            rtl ? room.left : room.right,
            14,
          ),
          child: DefaultTextStyle(
            style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    NothingPart part,
    RawDisclosureDetails details,
  ) {
    final c = part.colors;
    final type = part.type;
    final quiet = part.isDisabled ? c.inkOff : c.inkMuted;
    final least = part.look.minimumSize;
    final place = NothingRowPlace.maybeOf(context)?.resolve(part.direction);
    return part.surface(
      nothingRowFace(part).copyWith(
        // In a group it ends where its piece does, and at what it has opened.
        corners: place == null || !details.isExpanded
            ? place
            : BorderRadius.only(
                topLeft: place.topLeft,
                topRight: place.topRight,
              ),
      ),
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? 48,
        ),
        child: Padding(
          padding: part.padding(_room),
          child: IconTheme.merge(
            data: IconThemeData(color: part.iconInk(quiet), size: 18),
            child: Row(
              children: [
                Expanded(
                  child: NothingRowLayout(
                    lead: leading,
                    words: DefaultTextStyle(
                      style: part.text(type.body, part.ink(c.ink)),
                      child: title,
                    ),
                    end: trailing == null
                        ? null
                        : DefaultTextStyle(
                            style: type.secondary.copyWith(color: quiet),
                            child: trailing!,
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                AnimatedBuilder(
                  animation: details.animation,
                  builder: (context, arrow) => Transform.rotate(
                    angle: math.pi * details.animation.value,
                    child: arrow,
                  ),
                  child: const NothingIcon(NothingIcons.chevronDown),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
