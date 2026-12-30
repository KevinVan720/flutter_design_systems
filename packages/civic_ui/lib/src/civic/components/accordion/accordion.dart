import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/underline.dart';
import '../../parts/words.dart';
import '../../localizations.dart';
import '../../theme.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/style_slots.dart';

/// A section of a [CivicAccordion].
@immutable
class CivicAccordionSection {
  /// A section with [title] and [child].
  const CivicAccordionSection({
    required this.title,
    required this.child,
    this.summary,
  });

  /// The title.
  final String title;

  /// A line below the title that says what is in the section.
  final String? summary;

  /// The content, shown while it is open.
  final Widget child;
}

/// Sections that open and close below their titles, with "Show all sections"
/// above them.
///
/// Use it for a long page of which most people need only one section.
///
/// The accordion keeps which sections are open; to keep them yourself, set
/// [expanded] and [onExpandedChanged].
///
/// ```dart
/// CivicAccordion(
///   sections: [
///     CivicAccordionSection(
///       title: 'Who can apply',
///       child: Text('Anyone who lives in a permit zone.'),
///     ),
///     CivicAccordionSection(
///       title: 'What it costs',
///       child: Text('€60 a year.'),
///     ),
///   ],
/// )
/// ```
class CivicAccordion extends StatefulWidget {
  /// An accordion with [sections].
  const CivicAccordion({
    super.key,
    required this.sections,
    this.expanded,
    this.onExpandedChanged,
    this.initiallyExpanded = const {},
    this.showAllLabel,
    this.hideAllLabel,
    this.showLabel,
    this.hideLabel,
    this.headingLevel,
    this.style,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// The sections, in order.
  final List<CivicAccordionSection> sections;

  /// The indexes of the open sections; when null, the accordion keeps them
  /// itself.
  final Set<int>? expanded;

  /// Called with the indexes of the open sections when one opens or closes.
  final ValueChanged<Set<int>>? onExpandedChanged;

  /// The sections that are open at first, when [expanded] is null.
  final Set<int> initiallyExpanded;

  /// The label above the sections; [CivicLocalizations.showAllSectionsLabel]
  /// when null.
  final String? showAllLabel;

  /// The label above the sections while all are open;
  /// [CivicLocalizations.hideAllSectionsLabel] when null.
  final String? hideAllLabel;

  /// The label of a closed section's button; "Show" when null, or "Expand" in
  /// the app's language.
  final String? showLabel;

  /// The label of an open section's button; "Hide" when null, or "Collapse" in
  /// the app's language.
  final String? hideLabel;

  /// The level of the titles as headings for a screen reader, from 1 to 6; null
  /// gives them no level.
  final int? headingLevel;

  /// Its style, over [CivicThemeData.accordionStyle].
  ///
  /// Uses only `foreground`, `side`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `tapTargetSize` and `motion`.
  final CivicStyle? style;

  @override
  State<CivicAccordion> createState() => _CivicAccordionState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('sections', sections.map((s) => s.title)))
      ..add(IterableProperty<int>('expanded', expanded, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<int>>>.has(
          'onExpandedChanged',
          onExpandedChanged,
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicAccordionState extends State<CivicAccordion> {
  late Set<int> _own = {...widget.initiallyExpanded};

  Set<int> get _open => widget.expanded ?? _own;

  void _set(Set<int> next) {
    if (widget.expanded == null) setState(() => _own = next);
    widget.onExpandedChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final all =
        widget.sections.isNotEmpty &&
        _open.containsAll([for (var i = 0; i < widget.sections.length; i++) i]);
    // The rules between the sections: an app's side, else Civic's hairline.
    final side = RawStyleOf([widget.style, t.accordionStyle], const {}).side;
    final rule = side ?? BorderSide(color: t.rule);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.only(bottom: CivicSpacing.s8),
            child: _ShowWords(
              words: all
                  ? widget.hideAllLabel ??
                        CivicLocalizations.of(context).hideAllSectionsLabel
                  : widget.showAllLabel ??
                        CivicLocalizations.of(context).showAllSectionsLabel,
              open: all,
              style: widget.style,
              onPressed: () => _set(
                all
                    ? <int>{}
                    : {for (var i = 0; i < widget.sections.length; i++) i},
              ),
            ),
          ),
        ),
        RawAccordion<int>(
          expanded: _open,
          onExpansionChanged: _set,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, section) in widget.sections.indexed)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      top: rule,
                      bottom: i == widget.sections.length - 1
                          ? rule
                          : BorderSide.none,
                    ),
                  ),
                  child: _Section(
                    index: i,
                    section: section,
                    headingLevel: widget.headingLevel,
                    showLabel:
                        widget.showLabel ??
                        civicLocalizedText(
                          context,
                          'Show',
                          RawWidgetsLocalizations.of(context)
                              .collapsedIconTapHint,
                        ),
                    hideLabel:
                        widget.hideLabel ??
                        civicLocalizedText(
                          context,
                          'Hide',
                          RawWidgetsLocalizations.of(context)
                              .expandedIconTapHint,
                        ),
                    style: widget.style,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Show all sections" with its icon.
class _ShowWords extends StatelessWidget {
  const _ShowWords({
    required this.words,
    required this.open,
    required this.onPressed,
    required this.style,
  });

  final String words;
  final bool open;
  final VoidCallback onPressed;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.accordionStyle], const {});
    // An app's size slots size the line (its style, then the theme's); Civic's own stands a control high.
    final box = civicAskedBox(so, own: Size(0, t.controlHeight));
    final line = RawButton(
      onPressed: onPressed,
      expanded: open,
      semanticLabel: words,
      excludeSemantics: true,
      minimumSize: Size(box.minWidth, box.minHeight),
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => _Focusable(
        states: states,
        child: _Toggle(words: words, open: open, states: states, style: style),
      ),
    );
    if (!civicAsksSize(so) && so.tapTargetSize == null) return line;
    // A line smaller than the floor keeps the floor's target.
    return RawTapTargetPadding(
      minSize: civicTapTarget(context, so),
      child: ConstrainedBox(constraints: box, child: line),
    );
  }
}

/// A section with its title and content.
class _Section extends StatelessWidget {
  const _Section({
    required this.index,
    required this.section,
    required this.headingLevel,
    required this.showLabel,
    required this.hideLabel,
    required this.style,
  });

  final int index;
  final CivicAccordionSection section;
  final int? headingLevel;
  final String showLabel;
  final String hideLabel;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final summary = section.summary;
    // An app's size slots size the heading's button (its style, then the
    // theme's); Civic's own is as tall as its words.
    final sized = RawStyleOf([style, t.accordionStyle], const {});
    return RawDisclosure(
      value: index,
      heading: true,
      headingLevel: headingLevel,
      motion: sized.motion ?? t.motion.of(CivicMotionRole.panel),
      // The heading and its button are one node to a screen reader: a
      // heading that opens, saying whether it is open.
      headerBuilder: (context, details) => _sizedTrigger(
        context,
        sized,
        RawButton(
          onPressed: details.toggle,
          semanticLabel: summary == null
              ? section.title
              : '${section.title}, $summary',
          excludeSemantics: true,
          mouseCursor: SystemMouseCursors.click,
          builder: (context, states, _) {
            final so = RawStyleOf([style, t.accordionStyle], states);
            return _Focusable(
              states: states,
              child: _centredWhenSized(
                sized,
                Padding(
                  padding:
                      so.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(vertical: CivicSpacing.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: CivicSpacing.s4,
                    children: [
                      _Ink(
                        states: states,
                        rest: so.textStyle?.color ?? t.textPrimary,
                        builder: (ink) => Text(
                          section.title,
                          style: text.headingS
                              .merge(so.textStyle)
                              .copyWith(color: ink),
                        ),
                      ),
                      if (summary != null)
                        _Ink(
                          states: states,
                          rest: t.textSecondary,
                          builder: (ink) => Text(
                            summary,
                            style: text.body.copyWith(color: ink),
                          ),
                        ),
                      _Toggle(
                        words: details.isExpanded ? hideLabel : showLabel,
                        open: details.isExpanded,
                        states: states,
                        style: style,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      // Shutting, the content is gone to a screen reader and the keys at
      // once (the disclosure's); only its picture folds away.
      bodyBuilder: (context, details) => ClipRect(
        child: AnimatedBuilder(
          animation: details.animation,
          builder: (context, content) => Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: content,
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: CivicSpacing.s24),
            child: DefaultTextStyle.merge(
              style: text.body.copyWith(color: t.textPrimary),
              child: section.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// The background of a title with the focus.
class _Focusable extends StatelessWidget {
  const _Focusable({required this.states, required this.child});

  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return CivicSpringValue(
      value: states.contains(WidgetState.focused) ? 1 : 0,
      role: CivicMotionRole.focus,
      effects: true,
      builder: (context, focus, _) => CustomPaint(
        painter: CivicSurfacePainter(
          fill: t.focus.withValues(alpha: 0),
          edgeColor: t.onFocus,
          edgeHeight: 0,
          press: 0,
          focus: focus,
          focusColor: t.focus,
          barColor: t.focusBar,
          // The plate reaches past the words, so they stand inset on it.
          outset: CivicSpacing.s8,
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: CivicMetrics.bar),
          child: child,
        ),
      ),
    );
  }
}

/// A text that changes its colour with the focus.
class _Ink extends StatelessWidget {
  const _Ink({required this.states, required this.rest, required this.builder});

  final Set<WidgetState> states;
  final Color rest;
  final Widget Function(Color ink) builder;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return CivicSpringValue(
      value: states.contains(WidgetState.focused) ? 1 : 0,
      role: CivicMotionRole.focus,
      effects: true,
      builder: (context, focus, _) =>
          builder(Color.lerp(rest, t.onFocus, focus)!),
    );
  }
}

/// "Show" or "Hide" with its icon.
class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.words,
    required this.open,
    required this.states,
    required this.style,
  });

  final String words;
  final bool open;
  final Set<WidgetState> states;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.accordionStyle], states);
    final held = states.contains(WidgetState.pressed);
    final over = held || states.contains(WidgetState.hovered);
    final still = rawReduceMotionOf(context);
    return CivicSpringValue(
      value: over ? 1 : 0,
      role: CivicMotionRole.press,
      builder: (context, press, _) => CivicSpringValue(
        value: states.contains(WidgetState.focused) ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) {
          final ink = Color.lerp(
            Color.lerp(
              so.foregroundColor ?? t.action,
              t.textPrimary,
              held ? 1 : 0.45 * press,
            ),
            t.onFocus,
            focus,
          )!;
          return Row(
            mainAxisSize: MainAxisSize.min,
            spacing: CivicSpacing.s8,
            children: [
              CivicSpringValue(
                value: open ? 1 : 0,
                role: CivicMotionRole.state,
                // With less motion the arrow points the other way at once.
                builder: (context, turn, _) => Transform.rotate(
                  angle: (still ? (open ? 1 : 0) : turn) * math.pi,
                  child: CivicGlyph(
                    RawGlyph.expand,
                    size: 20,
                    color: ink,
                    applyTextScaling: true,
                  ),
                ),
              ),
              Flexible(
                child: CivicUnderlined(
                  style: text.body.copyWith(
                    color: ink,
                    decoration: TextDecoration.underline,
                    decorationThickness: t.underline.thicknessAt(press),
                    decorationStyle: t.underline.style,
                    decorationColor: Color.lerp(
                      t.underline.colorAt(ink, press),
                      t.onFocus.withValues(alpha: 0),
                      focus,
                    ),
                  ),
                  child: Text(words),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// [trigger] in the box [so]'s size slots ask, its target the style's `tapTargetSize` and at least the floor; [trigger]
// as it is when the style asks neither.
Widget _sizedTrigger(BuildContext context, RawStyleOf so, Widget trigger) =>
    civicAsksSize(so) || so.tapTargetSize != null
    ? RawTapTargetPadding(
        minSize: civicTapTarget(context, so),
        child: ConstrainedBox(constraints: civicAskedBox(so), child: trigger),
      )
    : trigger;

// [child] on the middle of a box taller than it, where [so] asks a size; [child] as it is otherwise.
Widget _centredWhenSized(RawStyleOf so, Widget child) => civicAsksSize(so)
    ? Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: child,
      )
    : child;
