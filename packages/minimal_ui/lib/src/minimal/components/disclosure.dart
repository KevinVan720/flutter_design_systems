/// A row that opens to show more, and a list of them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/styled.dart';
import '../glyphs.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';
import 'state_bleed.dart';

/// A row that opens to show more, such as advanced settings. For several that
/// belong together use a [MinimalAccordion].
///
/// It keeps by itself whether it is open; with [expanded] your app does.
///
/// ```dart
/// MinimalDisclosure(title: Text('Advanced'), child: Text('Webhooks, API keys and audit logs.'))
/// ```
class MinimalDisclosure extends StatefulWidget {
  /// A row titled [title] that opens to show [child].
  const MinimalDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.icon,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.padding = const EdgeInsets.only(bottom: MinimalSpacing.s12),
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.value,
    this.headingLevel,
    this.enabled = true,
  });

  /// The title.
  final Widget title;

  /// A second line under the title.
  final Widget? subtitle;

  /// An icon before the title.
  final Widget? icon;

  /// What it shows when it is open.
  final Widget child;

  /// Whether it is open at first, when [expanded] is null.
  final bool initiallyExpanded;

  /// Whether it is open; null keeps it inside.
  final bool? expanded;

  /// Called with the new state when it is pressed.
  final ValueChanged<bool>? onExpansionChanged;

  /// The padding around [child].
  final EdgeInsetsGeometry padding;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.disclosure];
  /// [WidgetState.selected] is an open one. `foregroundColor` and `textStyle`
  /// are the title's, `side` is the line below.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// What tells it from the others in a [MinimalAccordion], which then keeps
  /// whether it is open.
  final Object? value;

  /// The level of the title as a heading for a screen reader, from 1 to 6. When
  /// null, the accordion's; outside one it isn't a heading.
  final int? headingLevel;

  /// Whether it can be opened and closed.
  final bool enabled;

  @override
  State<MinimalDisclosure> createState() => _MinimalDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.only(bottom: MinimalSpacing.s12),
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _MinimalDisclosureState extends State<MinimalDisclosure> {
  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final motion = MinimalMotion.of(context);
    final section = _MinimalAccordionScope.maybeOf(context);
    final words = minimalSlotText(widget.title);
    // The behaviour is ui_core's: the expanded state, the Expand and
    // Collapse hints, the region, the arrows in an accordion and the focus
    // that comes back to the row as the region shuts round it.
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      enabled: widget.enabled,
      heading: section != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel ?? section?.headingLevel,
      regionLabel: words,
      motion: RawMotion.timed(duration: motion.base, curve: motion.curve),
      headerBuilder: (context, details) => _header(context, t, details, words),
      bodyBuilder: (context, details) => _MinimalDisclosureFold(
        animation: details.animation,
        child: Padding(padding: widget.padding, child: widget.child),
      ),
      layoutBuilder: (context, header, body) {
        final so = RawStyleOf([
          widget.style,
          t.components.disclosure,
        ], const {});
        return DecoratedBox(
          decoration: BoxDecoration(border: Border(bottom: so.rule(t.rule))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, ?body],
          ),
        );
      },
    );
  }

  Widget _header(
    BuildContext context,
    MinimalThemeData t,
    RawDisclosureDetails details,
    String? words,
  ) {
    final open = details.isExpanded;
    final enabled = details.toggle != null;
    final motion = MinimalMotion.of(context);
    final subtitle = widget.subtitle;
    final leading = widget.icon;
    final so = RawStyleOf(
      [widget.style, t.components.disclosure],
      {if (open) WidgetState.selected, if (!enabled) WidgetState.disabled},
    );
    final OutlinedBorder? face = so.shaped
        ? so.outline(t, RawCorner.none)
        : null;
    final fill = so.backgroundColor;
    final lift = so.lift(t, null);
    final glyph = so.iconSize ?? MinimalIconSize.i16;
    final ink = so.iconColor;
    // Unstyled, the words and the chevron stay on the column's keylines and
    // the row's hover, press and focus reach its padding past them on each
    // side.
    final bleed = so.paddingIn(context) == null ? MinimalSpacing.s12 : 0.0;
    Widget row = Padding(
      padding:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(
            vertical: MinimalSpacing.s8,
            horizontal: MinimalSpacing.s12,
          ),
      child: Row(
        children: [
          if (leading != null) ...[
            minimalGlyph(leading, size: glyph, color: ink),
            const SizedBox.square(dimension: MinimalSpacing.s8 + 2),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                minimalText(
                  widget.title,
                  style: so.text(
                    t.body.medium,
                    so.foregroundColor ?? t.foreground,
                  ),
                ),
                if (subtitle != null)
                  minimalText(
                    subtitle,
                    style: t.bodySmall.c(t.mutedForeground),
                  ),
              ],
            ),
          ),
          const SizedBox.square(dimension: MinimalSpacing.s8),
          // The chevron turns with the region: open, it points up.
          AnimatedBuilder(
            animation: details.animation,
            builder: (context, chevron) => Transform.rotate(
              angle: details.animation.value.clamp(0.0, 1.0) * math.pi,
              child: chevron,
            ),
            child: MinimalGlyph(RawGlyph.expand, size: glyph, color: ink),
          ),
        ],
      ),
    );
    if (fill != null || lift != null || face != null) {
      row = DecoratedBox(
        decoration: minimalFrame(
          face ?? const RoundedRectangleBorder(),
          fill: fill,
          shadows: lift,
        ),
        child: row,
      );
    }
    final press = MinimalPressable(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onPressed: details.toggle,
      enabled: enabled,
      radius: face == null ? 0 : null,
      shape: face,
      style: so.press,
      semanticLabel: words,
      // A title that is more than words says itself.
      child: ExcludeSemantics(
        excluding: words != null,
        child: ConstrainedBox(
          constraints: so.boxConstraints(
            BoxConstraints(
              minHeight: math.max(t.rowHeight, so.tapTargetSize?.height ?? 0),
            ),
          ),
          child: row,
        ),
      ),
    );
    // Turned off, the row dims as every turned-off Minimal control does.
    return StateBleed(
      by: bleed,
      child: enabled
          ? press
          : AnimatedOpacity(
              opacity: t.disabledOpacity,
              duration: motion.fast,
              child: press,
            ),
    );
  }
}

// How a [MinimalDisclosure]'s region folds: its height grows from nothing
// as it fades in, on the region's [animation] (a disclosure's
// [RawDisclosureDetails.animation]), and shrinks as it fades out. It is
// clipped only while it moves, so a settled child's focus ring still paints
// outside its edge.
class _MinimalDisclosureFold extends StatelessWidget {
  const _MinimalDisclosureFold({required this.animation, required this.child});

  final Animation<double> animation;

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final shown = animation.value.clamp(0.0, 1.0);
      return ClipRect(
        clipBehavior: shown < 1 ? Clip.hardEdge : Clip.none,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: shown,
          child: Opacity(opacity: shown, child: child),
        ),
      );
    },
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Animation<double>>('animation', animation),
    );
  }
}

/// A list of [MinimalDisclosure]s that belong together, such as questions and
/// answers. Several can be open at once unless [multiple] is false.
///
/// Give each a `value`; one without keeps by itself whether it is open.
///
/// ```dart
/// MinimalAccordion<String>(multiple: false, initiallyExpanded: const {'ship'}, children: const [MinimalDisclosure(value: 'ship', title: Text('Shipping'), child: Text('Ships in two days.')), MinimalDisclosure(value: 'returns', title: Text('Returns'), child: Text('Free for 30 days.'))])
/// ```
class MinimalAccordion<T> extends StatelessWidget {
  /// An accordion with [children].
  const MinimalAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
  });

  /// The rows, usually [MinimalDisclosure]s.
  final List<Widget> children;

  /// The values of the open rows; null keeps them inside, starting with
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The values of the rows that are open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open rows when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several rows can be open at once.
  final bool multiple;

  /// Whether the open row can be closed when [multiple] is false.
  final bool collapsible;

  /// The level of the titles as headings for a screen reader, from 1 to 6. A
  /// row's own wins.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _MinimalAccordionScope(
      headingLevel: headingLevel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

/// Tells a [MinimalDisclosure] that it is in a [MinimalAccordion].
class _MinimalAccordionScope extends InheritedWidget {
  const _MinimalAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _MinimalAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MinimalAccordionScope>();

  @override
  bool updateShouldNotify(_MinimalAccordionScope old) =>
      headingLevel != old.headingLevel;
}
