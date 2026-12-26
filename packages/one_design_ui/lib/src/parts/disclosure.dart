import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../face/outline.dart';
import '../face/surface.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list_tile.dart' show OneRowPlace;
import 'row_layout.dart';

/// A row that opens what stands under it.
///
/// Alone it keeps its own state, or takes [expanded] from the app. In an
/// `OneAccordion` it needs a [value], and the accordion says which are
/// open.
///
/// ```dart
/// const OneDisclosure(
///   title: Text('Where to pick it up'),
///   child: Text('At the desk by the door, until six.'),
/// )
/// ```
///
/// {@category Containers}
class OneDisclosure extends StatelessWidget {
  /// A row that says [title] and opens [child].
  const OneDisclosure({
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

  /// Whether what it opens keeps its state while it is closed.
  final bool maintainState;

  /// Its look over [OneThemeData.disclosureStyle]: the row's face, the words, the icons, the corner, the padding,
  /// the least size and the cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final layers = [style, theme.disclosureStyle];
    return RawDisclosure(
      value: value,
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      enabled: enabled,
      heading: true,
      maintainState: maintainState,
      motion: rawReduceMotionOf(context) ? RawMotion.none : OneMotion.fold,
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        mouseCursor: OnePart.cursor(layers, enabled: details.toggle != null),
        builder: (context, states, _) => OnePressable(
          child: _row(OnePart(context, layers, states), details),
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
            leading == null ? 24 : 72,
            0,
            24,
            16,
          ),
          child: DefaultTextStyle(
            style: theme.textTheme.reading.copyWith(
              color: theme.colors.inkSoft,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _row(OnePart part, RawDisclosureDetails details) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final quiet = part.isDisabled ? c.inkOff : c.inkMuted;
    final least = part.look.minimumSize;
    return Builder(
      builder: (context) => OneSurface(
        states: part.states,
        feel: part.feel,
        // The first and the last row of a card have its corners.
        corners: part.isFocused
            ? OneCorners.all
            : OneRowPlace.of(context).corners,
        face: part
            .face(OneFace(fill: c.card.withValues(alpha: 0), lineGap: -3))
            .copyWith(edgeWidth: 0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? 0,
            minHeight: least?.height ?? part.height(52),
          ),
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: part.iconInk(quiet), size: 24),
              child: Row(
                children: [
                  Expanded(
                    child: OneRowLayout(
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
                  const SizedBox(width: 12),
                  AnimatedBuilder(
                    animation: details.animation,
                    builder: (context, arrow) => Transform.rotate(
                      angle: math.pi * details.animation.value,
                      child: arrow,
                    ),
                    child: OneIcon(
                      OneIcons.chevronDown,
                      size: 18,
                      color: part.isDisabled ? c.inkOff : c.inkMuted,
                      applyTextScaling: false,
                    ),
                  ),
                ],
              ),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
