import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_layout.dart';

/// The height of the titles of a [SpectrumDisclosure].
///
/// {@category Containers}
enum SpectrumDisclosureDensity {
  /// Low titles.
  compact,

  /// The default height.
  regular,

  /// High titles.
  spacious,
}

/// A title that shows or hides its content when pressed.
///
/// Put several into a [SpectrumAccordion], which sets their [size], [density]
/// and [quiet].
///
/// ```dart
/// SpectrumDisclosure(
///   title: const Text('Hours'),
///   child: const Text('They are counted by the quarter.'),
/// )
/// ```
///
/// {@category Containers}
class SpectrumDisclosure extends StatelessWidget {
  /// A disclosure with [title].
  const SpectrumDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.value,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.enabled = true,
    this.size,
    this.density,
    this.quiet,
    this.headingLevel,
    this.maintainState = false,
    this.style,
  });

  /// The title.
  final Widget title;

  /// The content.
  final Widget child;

  /// A button at the end of the title, which has its own press.
  final Widget? trailing;

  /// The value it stands for in the [SpectrumAccordion.expanded] of its group.
  final Object? value;

  /// Whether it is open; when null, it keeps this itself.
  final bool? expanded;

  /// Whether it is open at first, when [expanded] is null.
  final bool initiallyExpanded;

  /// Called with the new value when the title is pressed.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be opened and closed.
  final bool enabled;

  /// The size of the title; when null, that of its accordion, or medium without
  /// one.
  final SpectrumSize? size;

  /// The height of the title; when null, that of its accordion.
  final SpectrumDisclosureDensity? density;

  /// Whether it has no lines above and below; when null, as in its accordion.
  final bool? quiet;

  /// The level of the title as a heading for a screen reader, from 1 to 6.
  final int? headingLevel;

  /// Whether [child] keeps its state while it is hidden.
  final bool maintainState;

  /// The style of the title, over [SpectrumThemeData.disclosureStyle].
  ///
  /// Doesn't use `side`, `shadows` and `iconSize`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final group = _Group.maybeOf(context);
    final own = size ?? group?.size ?? SpectrumSize.m;
    final bare = quiet ?? group?.quiet ?? false;
    final layers = [style, SpectrumTheme.of(context).disclosureStyle];
    final part = SpectrumPart(context, layers, const {}, size: own);
    final line = BorderSide(color: part.colors.gray[200]);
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
              duration: Duration(milliseconds: 150),
              curve: spectrumEase,
            ),
      layoutBuilder: (context, header, body) => DecoratedBox(
        decoration: BoxDecoration(
          border: bare
              ? null
              : Border(
                  top: line,
                  bottom: group == null || group.isLast
                      ? line
                      : BorderSide.none,
                ),
        ),
        child: Padding(
          padding: bare
              ? EdgeInsets.zero
              : EdgeInsets.only(
                  top: 1,
                  bottom: group == null || group.isLast ? 1 : 0,
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // What stands at its end is reached apart from it.
              if (trailing case final end?)
                SpectrumRowLayout(words: header, end: end, gap: 4)
              else
                header,
              ?body,
            ],
          ),
        ),
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        mouseCursor: SpectrumPart.cursor(
          layers,
          enabled: details.toggle != null,
        ),
        builder: (context, states, _) => _title(
          SpectrumPart(context, layers, states, size: own),
          details,
          bare: bare,
          density:
              density ?? group?.density ?? SpectrumDisclosureDensity.regular,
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
          padding: EdgeInsets.fromLTRB(_side(own), 8, _side(own), 16),
          child: DefaultTextStyle(
            style: part.type.body.m.copyWith(color: part.colors.body),
            child: child,
          ),
        ),
      ),
    );
  }

  static double _side(SpectrumSize size) => switch (size) {
    SpectrumSize.xs || SpectrumSize.s => 8,
    SpectrumSize.m => 9,
    SpectrumSize.l => 12,
    SpectrumSize.xl => 15,
  };

  Widget _title(
    SpectrumPart part,
    RawDisclosureDetails details, {
    required bool bare,
    required SpectrumDisclosureDensity density,
  }) {
    final c = part.colors;
    final height =
        part.look.minimumSize?.height ??
        part.px(
          const [
            [18.0, 24.0, 32.0],
            [24.0, 32.0, 40.0],
            [32.0, 40.0, 48.0],
            [40.0, 48.0, 56.0],
          ][math.max(0, part.size.index - 1)][density.index],
        );
    final room = height * 3 / 8 - 1;
    final title = part.type.title.of(part.size);
    final words = part
        .text(title, part.ink(part.inkOwn))
        .copyWith(
          height: const [1.28571, 1.28571, 1.25, 1.22222, 1.2][part.size.index],
        );
    final mark = part.px(switch (part.size) {
      SpectrumSize.xs || SpectrumSize.s || SpectrumSize.m => 10,
      SpectrumSize.l => 12,
      SpectrumSize.xl => 14,
    });
    final over = c.gray[1000];
    return part.surface(
      SpectrumFace(
        fill: part.isDisabled
            ? over.withValues(alpha: 0)
            : part.isPressed
            ? over.withValues(alpha: c.isDark ? 0.17 : 0.15)
            : part.isActive
            ? over.withValues(alpha: c.isDark ? 0.11 : 0.09)
            : over.withValues(alpha: 0),
        radius: part.isFocused || bare ? part.radius : 0,
        // Inside: the next title leaves no room for a ring.
        focusGap: -2,
      ),
      sinks: false,
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Padding(
          padding: part.padding(EdgeInsets.symmetric(horizontal: room)),
          child: Row(
            spacing: room,
            children: [
              AnimatedBuilder(
                animation: details.animation,
                builder: (context, mark) {
                  final turn = details.animation.value * math.pi / 2;
                  final ltr = part.direction == TextDirection.ltr;
                  return Transform.rotate(
                    angle: ltr ? turn : math.pi - turn,
                    child: mark,
                  );
                },
                child: SpectrumMark(
                  switch (part.size) {
                    SpectrumSize.xs ||
                    SpectrumSize.s => SpectrumMarks.chevron75,
                    SpectrumSize.m => SpectrumMarks.chevron100,
                    SpectrumSize.l => SpectrumMarks.chevron200,
                    SpectrumSize.xl => SpectrumMarks.chevron300,
                  },
                  width: mark,
                  color: part.iconInk(part.inkOwn),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: math.max(
                      0,
                      (height - words.fontSize! * words.height!) / 2,
                    ),
                  ),
                  child: DefaultTextStyle(style: words, child: this.title),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null))
      ..add(
        FlagProperty(
          'maintainState',
          value: maintainState,
          ifTrue: 'maintainState',
        ),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// Several [SpectrumDisclosure]s below each other.
///
/// Give each of them a [SpectrumDisclosure.value]; [expanded] has the values of
/// the open ones.
///
/// ```dart
/// SpectrumAccordion<String>(
///   initiallyExpanded: const {'hours'},
///   children: const [
///     SpectrumDisclosure(
///       value: 'hours',
///       title: Text('Hours'),
///       child: Text('They are counted by the quarter.'),
///     ),
///     SpectrumDisclosure(
///       value: 'invoices',
///       title: Text('Invoices'),
///       child: Text('They go out on the first of the month.'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class SpectrumAccordion<T> extends StatelessWidget {
  /// An accordion with [children].
  const SpectrumAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.size = SpectrumSize.m,
    this.density = SpectrumDisclosureDensity.regular,
    this.quiet = false,
  });

  /// The disclosures.
  final List<Widget> children;

  /// The values of the open ones; when null, it keeps them itself.
  final Set<T>? expanded;

  /// The values of those that are open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values that should be open when a title is pressed.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open.
  final bool multiple;

  /// Whether the last open one can be closed.
  final bool collapsible;

  /// The size of the titles.
  final SpectrumSize size;

  /// The height of the titles.
  final SpectrumDisclosureDensity density;

  /// Whether there are no lines between them.
  final bool quiet;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed)
          _Group(
            size: size,
            density: density,
            quiet: quiet,
            isLast: i == children.length - 1,
            child: child,
          ),
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(
        FlagProperty('collapsible', value: collapsible, ifTrue: 'collapsible'),
      )
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(FlagProperty('quiet', value: quiet, ifTrue: 'quiet'));
  }
}

class _Group extends InheritedWidget {
  const _Group({
    required this.size,
    required this.density,
    required this.quiet,
    required this.isLast,
    required super.child,
  });

  final SpectrumSize size;
  final SpectrumDisclosureDensity density;
  final bool quiet, isLast;

  static _Group? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Group>();

  @override
  bool updateShouldNotify(_Group old) =>
      old.size != size ||
      old.density != density ||
      old.quiet != quiet ||
      old.isLast != isLast;
}
