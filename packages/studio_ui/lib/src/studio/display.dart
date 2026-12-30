/// Components that show content: sections that open, tables, lists of terms,
/// timelines, avatars, badges, tags and pictures.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'component_themes.dart';
import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'pointer_light.dart';
import 'state_bleed.dart';
import 'words.dart';
import 'parts/on_glass.dart';

/// A section that opens and closes with a press on its title. In a
/// [StudioAccordion] it is one of its sections, named by its [value].
///
/// ```dart
/// StudioDisclosure(title: Text('Show notes'), child: Text(notes))
/// ```
class StudioDisclosure extends StatefulWidget {
  /// A section with [title] and [child].
  const StudioDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.style,
    this.value,
    this.headingLevel,
  });

  /// What stands for it in a [StudioAccordion]. When null, it keeps by itself
  /// whether it is open.
  final Object? value;

  /// The level of the title as a heading, from 1 to 6, for a screen reader.
  /// Null uses that of the [StudioAccordion]; without one the title is no
  /// heading.
  final int? headingLevel;

  /// Its style, over [StudioComponentThemes.disclosure].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// The title, which is always shown.
  final Widget title;

  /// The content shown while it is open.
  final Widget child;

  /// Whether it is open at first.
  final bool initiallyExpanded;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<StudioDisclosure> createState() => _StudioDisclosureState();

  Widget _styled(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.disclosure,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final section = _StudioAccordionScope.maybeOf(context);
    final words = studioPlainText(title);
    return RawDisclosure(
      value: value,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      heading: section != null || headingLevel != null,
      headingLevel: headingLevel ?? section?.headingLevel,
      regionLabel: words,
      // The answer keeps its state while shut, as it always has.
      maintainState: true,
      // The body slides out on an ease-out over 200 ms.
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
      ),
      headerBuilder: (context, details) => _header(context, details, words),
      bodyBuilder: (context, details) => _body(context, details),
    );
  }

  Widget _header(
    BuildContext context,
    RawDisclosureDetails details,
    String? words,
  ) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final open = details.isExpanded;
    // The title and the wedge stay 8 in from the column's edges, as the body
    // is; the head's recess and edge light reach 12 round them, past the
    // edges by 4, as far as the head is tall round its words.
    return StateBleed(
      by: _headBleed,
      child: RawButton(
        onPressed: details.toggle,
        semanticLabel: words,
        excludeSemantics: words != null,
        builder: (context, states, _) => AnimatedStudioSurface(
          motion: StudioTheme.of(context).motion.lamp,
          decoration: RawStyleOf([style, theme.components.disclosure], states)
              .reliefOn(
                c.recessDecoration.copyWith(
                  radius: theme.radiusSmall,
                  presence: states.contains(WidgetState.pressed) ? 1 : 0,
                  focus: studioEdgeLight(c, states),
                ),
              ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: theme.controlHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StudioSpacing.small + _headBleed,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: StudioSlotText(
                      title,
                      style: theme.textTheme.body.copyWith(
                        color: c.legend,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // The wedge turns with the body: open, it points up.
                  AnimatedBuilder(
                    animation: details.animation,
                    builder: (context, wedge) => Transform.rotate(
                      angle: details.animation.value.clamp(0.0, 1.0) * math.pi,
                      child: wedge,
                    ),
                    child: StudioGlyph(
                      RawGlyph.expand,
                      size: StudioIconSizes.medium,
                      color: open ? c.litLegend : c.legendMuted,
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

  static const double _headBleed = StudioSpacing.tight;

  Widget _body(BuildContext context, RawDisclosureDetails details) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return AnimatedBuilder(
      animation: details.animation,
      builder: (context, body) => ClipRect(
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: details.animation.value.clamp(0.0, 1.0),
          child: body,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          StudioSpacing.small,
          StudioSpacing.small,
          StudioSpacing.small,
          StudioSpacing.medium,
        ),
        child: DefaultTextStyle.merge(
          style: theme.textTheme.body.copyWith(color: c.legend),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _StudioDisclosureState extends State<StudioDisclosure> {
  @override
  Widget build(BuildContext context) => widget._styled(context);
}

/// Sections that open and close, several at once or, when [multiple] is false,
/// one at a time. The up and down arrow keys, Home and End move between the
/// titles.
///
/// It keeps by itself which ones are open, by the `value` of each
/// [StudioDisclosure], unless you give [expanded].
///
/// ```dart
/// StudioAccordion<String>(multiple: false, children: const [StudioDisclosure(value: 'notes', title: Text('Show notes'), child: Text('Recorded live.')), StudioDisclosure(value: 'credits', title: Text('Credits'), child: Text('Mixed by Ana.'))])
/// ```
class StudioAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [StudioDisclosure]s.
  const StudioAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
  });

  /// The sections, in order.
  final List<Widget> children;

  /// The values of the open sections; null keeps them inside.
  final Set<T>? expanded;

  /// The values of the sections open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open sections.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections can be open at once.
  final bool multiple;

  /// Whether the open section can be closed when [multiple] is false.
  final bool collapsible;

  /// The level of the titles as headings, from 1 to 6. A section's own
  /// `headingLevel` comes first.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _StudioAccordionScope(
      headingLevel: headingLevel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: StudioSpacing.tight,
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

// Tells a StudioDisclosure it is a section of a StudioAccordion: a heading,
// at the accordion's level.
class _StudioAccordionScope extends InheritedWidget {
  const _StudioAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _StudioAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StudioAccordionScope>();

  @override
  bool updateShouldNotify(_StudioAccordionScope old) =>
      headingLevel != old.headingLevel;
}

/// A column of a [StudioTable].
@immutable
class StudioTableColumn {
  /// A column with [label].
  const StudioTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// Its name, at the top.
  final Widget label;

  /// Whether it holds numbers, which then stand at the end and have equal
  /// width.
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

/// A table that only shows text. For one whose rows can be sorted and selected,
/// use [StudioDataTable].
///
/// ```dart
/// StudioTable(columns: const [StudioTableColumn(Text('Episode')), StudioTableColumn(Text('Plays'), numeric: true)], rows: const [['Pilot', '1,204']])
/// ```
class StudioTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const StudioTable({
    super.key,
    required this.columns,
    required this.rows,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.table].
  final StudioStyle? style;

  /// The columns, in order.
  final List<StudioTableColumn> columns;

  /// The rows, each with a text for every column.
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.table,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    const pad = EdgeInsets.symmetric(
      horizontal: StudioSpacing.medium,
      vertical: StudioSpacing.medium - 2,
    );
    Widget row(List<Widget> cells) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, cell) in cells.indexed)
          Expanded(flex: columns[i].flex, child: cell),
      ],
    );
    return StudioSurface(
      decoration: RawStyleOf(
        [style, theme.components.table],
        const {},
      ).reliefOn(c.displayDecoration.copyWith(radius: theme.radiusDisplay)),
      child: Padding(
        padding: const EdgeInsets.all(StudioMetrics.recessInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              child: row([
                for (final col in columns)
                  Padding(
                    padding: pad,
                    child: Align(
                      alignment: col.numeric
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: StudioLegend(
                        StudioSlotText(col.label),
                        color: c.onDisplayMuted,
                      ),
                    ),
                  ),
              ]),
            ),
            for (final words in rows) ...[
              Container(height: 1, color: c.displayLine),
              Semantics(
                container: true,
                child: row([
                  for (final (i, w) in words.indexed)
                    Padding(
                      padding: pad,
                      child: Text(
                        w,
                        textAlign: columns[i].numeric
                            ? TextAlign.end
                            : TextAlign.start,
                        style: theme.textTheme.body.copyWith(
                          color: c.onDisplay,
                          fontFeatures: columns[i].numeric
                              ? const [FontFeature.tabularFigures()]
                              : null,
                        ),
                      ),
                    ),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length));
  }
}

/// A term with its value in a [StudioDescriptionList].
@immutable
class StudioDescription {
  /// [term] with [detail].
  const StudioDescription(this.term, this.detail);

  /// The term.
  final Widget term;

  /// Its value.
  final Widget detail;
}

/// A list of terms with their values beside them, or below them when there is
/// too little space.
///
/// ```dart
/// StudioDescriptionList(entries: const [StudioDescription(Text('Length'), Text('42 min')), StudioDescription(Text('Format'), Text('Stereo, 48 kHz'))])
/// ```
class StudioDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const StudioDescriptionList({super.key, required this.entries, this.style});

  /// Its style, over [StudioComponentThemes.descriptionList].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The terms and values, in order.
  final List<StudioDescription> entries;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.descriptionList,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth >= 420;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, e) in entries.indexed) ...[
              if (i > 0) const StudioGroove(),
              Semantics(
                container: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: StudioSpacing.medium - 2,
                  ),
                  child: Flex(
                    direction: side ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: side ? 160 : null,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: side ? 3 : 0,
                            bottom: side ? 0 : StudioSpacing.tight,
                          ),
                          child: StudioLegend(StudioSlotText(e.term)),
                        ),
                      ),
                      if (side)
                        Expanded(
                          child: _detail(
                            theme,
                            c,
                            (studioPlainText(e.detail) ?? ''),
                          ),
                        )
                      else
                        _detail(theme, c, (studioPlainText(e.detail) ?? '')),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _detail(StudioThemeData theme, StudioColors c, String words) =>
      Text(words, style: theme.textTheme.body.copyWith(color: c.legend));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// One entry of a [StudioTimeline].
@immutable
class StudioTimelineEntry {
  /// An entry with [title].
  const StudioTimelineEntry({
    required this.title,
    this.time,
    this.detail,
    this.done = false,
    this.mark,
  });

  /// What happens.
  final Widget title;

  /// The time.
  final Widget? time;

  /// More about it, below the title.
  final Widget? detail;

  /// Whether it is done, with its light on.
  final bool done;

  /// A small widget in place of the light, as a `StudioWorkMark`. It should be
  /// 20 wide at the normal text size. A screen reader reads its state then, not
  /// [done].
  final Widget? mark;
}

/// Events in order along a line, each with a light that is on when it is done.
/// The line is lit down to the last of these.
///
/// ```dart
/// StudioTimeline(entries: const [StudioTimelineEntry(title: Text('Recorded'), time: Text('Mon 14:00'), done: true), StudioTimelineEntry(title: Text('Published'), time: Text('Thu 09:00'))])
/// ```
class StudioTimeline extends StatelessWidget {
  /// A timeline with [entries], the first at the top.
  const StudioTimeline({super.key, required this.entries, this.style});

  /// Its style, over [StudioComponentThemes.timeline].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The entries, in order.
  final List<StudioTimelineEntry> entries;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.timeline,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final markSize = MediaQuery.textScalerOf(context).scale(20);
    final rail = entries.any((e) => e.mark != null)
        ? math.max(24.0, markSize + 4)
        : 24.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          Semantics(
            container: true,
            label: e.done && e.mark == null
                ? StudioLocalizations.of(context).doneLabel
                : null,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: rail,
                    child: Column(
                      children: [
                        if (e.mark case final mark?)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: StudioSpacing.hair,
                            ),
                            child: mark,
                          )
                        else ...[
                          const SizedBox(height: StudioMetrics.lampDrop),
                          StudioLamp(on: e.done, size: 10),
                        ],
                        if (i < entries.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              margin: const EdgeInsets.symmetric(
                                vertical: StudioSpacing.hair,
                              ),
                              decoration: RawBoxDecoration(
                                color: e.done && entries[i + 1].done
                                    ? c.indicator
                                    : c.groove,
                                boxShadow: e.done && entries[i + 1].done
                                    ? [
                                        BoxShadow(
                                          color: c.indicator.withValues(
                                            alpha: 0.4,
                                          ),
                                          blurRadius: 3,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: StudioSpacing.medium),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < entries.length - 1
                            ? StudioSpacing.large
                            : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                child: StudioSlotText(
                                  e.title,
                                  style: theme.textTheme.body.copyWith(
                                    color: c.legend,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (e.time != null)
                                StudioSlotText(
                                  e.time!,
                                  style: theme.textTheme.caption.copyWith(
                                    color: c.legendMuted,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          if (e.detail != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: StudioSpacing.tight,
                              ),
                              child: StudioSlotText(
                                e.detail!,
                                style: theme.textTheme.secondary.copyWith(
                                  color: c.legendMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

String _initials(String name, Locale? locale) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  final letters = [
    for (final p in parts) upperCaseFor(p.characters.first, locale),
  ];
  if (letters.isEmpty) return '?';
  if (letters.length == 1) return letters.first;
  return letters.first + letters.last;
}

// An avatar's diameter: one under 40 grows with the reader's text, up to 40.
double _avatarSide(BuildContext context, double size) => size < 40
    ? math.min(40.0, MediaQuery.textScalerOf(context).scale(size))
    : size;

// Initials in a porthole [size] across.
TextStyle _avatarLetters(StudioThemeData theme, double size) => theme
    .textTheme
    .label
    .copyWith(fontSize: size * 0.36, height: 1, fontWeight: FontWeight.w600);

/// The picture of a person in a round metal edge, or their initials when there
/// is none.
///
/// ```dart
/// const StudioAvatar(name: 'Noor Haddad')
/// ```
class StudioAvatar extends StatelessWidget {
  /// An avatar for [name].
  const StudioAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.avatar].
  final StudioStyle? style;

  /// The person's name, for the initials and for a screen reader.
  final String name;

  /// The picture; null shows the initials.
  final ImageProvider? image;

  /// The diameter. One below 40 grows with the user's text size, up to 40.
  final double size;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.avatar,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final size = _avatarSide(context, this.size);
    final initials = Center(
      // The initials are sized to the disc, which grows with the reader's
      // text: the name is read whole by a screen reader.
      child: Text(
        _initials(name, Localizations.maybeLocaleOf(context)),
        textScaler: TextScaler.noScaling,
        style: _avatarLetters(theme, size).copyWith(color: c.onReadout),
      ),
    );
    return Semantics(
      image: true,
      label: name,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: StudioSurface(
          decoration: RawStyleOf([
            style,
            theme.components.avatar,
          ], const {}).reliefOn(c.keyDecoration.copyWith(radius: size / 2)),
          child: Padding(
            padding: EdgeInsets.all(
              size < StudioMetrics.smallAvatar
                  ? StudioSpacing.hair
                  : StudioMetrics.lip,
            ),
            child: ClipOval(
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.readout),
                child: image == null
                    ? initials
                    : Image(
                        image: image!,
                        fit: BoxFit.cover,
                        width: size,
                        height: size,
                        errorBuilder: (_, _, _) => initials,
                      ),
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
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size));
  }
}

/// The avatars of several people, one partly over the other, with the number of
/// those that don't show.
///
/// ```dart
/// StudioAvatarGroup(names: const ['Noor Haddad', 'Teo Park', 'Ama Boateng'])
/// ```
class StudioAvatarGroup extends StatelessWidget {
  /// A group of avatars for [names].
  const StudioAvatarGroup({
    super.key,
    required this.names,
    this.max = 4,
    this.size = 36,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.avatar].
  final StudioStyle? style;

  /// The people's names.
  final List<String> names;

  /// How many avatars show at most.
  final int max;

  /// The diameter of an avatar.
  final double size;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.avatar,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final shown = names.take(max).toList();
    final more = names.length - shown.length;
    // It grows with the reader's text as its portholes do.
    final size = _avatarSide(context, this.size);
    final countStyle = theme.textTheme.readout.copyWith(
      fontSize: size * 0.32,
      height: 1,
      color: c.readoutLit,
    );
    // The first on top, each over a third of the next, less where that would
    // cover a letter.
    final step = avatarGroupStep(
      context,
      step: size * 0.68,
      size: size,
      ring: 0,
      initials: [
        for (final name in shown.skip(1))
          (
            _initials(name, Localizations.maybeLocaleOf(context)),
            _avatarLetters(theme, size),
          ),
        if (more > 0)
          (
            '+${RawWidgetsLocalizations.of(context).formatDecimal(more)}',
            countStyle,
          ),
      ],
    );
    final count = shown.length + (more > 0 ? 1 : 0);
    return Semantics(
      label: names.join(', '),
      excludeSemantics: true,
      child: SizedBox(
        width: step * (count - 1) + size,
        height: size,
        child: Stack(
          children: [
            if (more > 0)
              PositionedDirectional(
                start: step * shown.length,
                child: SizedBox.square(
                  dimension: size,
                  child: StudioSurface(
                    decoration: RawStyleOf(
                      [style, theme.components.avatar],
                      const {},
                    ).reliefOn(c.keyDecoration.copyWith(radius: size / 2)),
                    child: Padding(
                      padding: const EdgeInsets.all(StudioMetrics.lip),
                      child: ClipOval(
                        child: ColoredBox(
                          color: c.readout,
                          child: Center(
                            child: Text(
                              '+${RawWidgetsLocalizations.of(context).formatDecimal(more)}',
                              // "+2" in either direction.
                              textDirection: TextDirection.ltr,
                              textScaler: TextScaler.noScaling,
                              style: countStyle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            for (var i = shown.length - 1; i >= 0; i--)
              PositionedDirectional(
                start: step * i,
                child: StudioAvatar(name: shown[i], size: this.size),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<String>('names', names));
  }
}

/// A badge: a small number, or a light when [count] is null, at the top corner
/// of [child]. Above 99 it shows `99+`, while a screen reader reads the number.
///
/// ```dart
/// StudioBadge(count: 3, child: const Icon(LucideIcons.bell))
/// ```
class StudioBadge extends StatelessWidget {
  /// A badge with [count] on [child], or on its own.
  const StudioBadge({
    super.key,
    this.child,
    this.count,
    this.show = true,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.badge].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// What it marks; null shows the badge on its own. It covers a corner of the
  /// child, so put it beside one that is smaller than itself.
  final Widget? child;

  /// The number; null shows a light.
  final int? count;

  /// Whether it shows.
  final bool show;

  /// What a screen reader reads for it, as "3 new"; null reads the number.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.badge,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    if (!show) return child ?? const SizedBox.shrink();
    final n = count;
    // The count in the reader's digits.
    final words = RawWidgetsLocalizations.of(context);
    final label = n == null
        ? ''
        : n > 99
        ? '${words.formatDecimal(99)}+'
        : words.formatDecimal(n);
    final style = theme.textTheme.readout.copyWith(
      fontSize: 11,
      height: 1,
      color: c.readoutLit,
      shadows: theme.readoutGlow(c.readoutLit, alpha: 0.5, blur: 4),
    );
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    final width = n == null
        ? 8.0
        : math.max(20.0, painter.width.ceilToDouble() + 11);
    final height = n == null
        ? 8.0
        : math.max(18.0, painter.height.ceilToDouble() + 6);
    painter.dispose();
    final mark = ExcludeSemantics(
      child: n == null
          ? const StudioLamp(on: true, size: 8)
          : Container(
              width: width,
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.readout,
                borderRadius: BorderRadius.circular(theme.radiusSmall),
                border: Border.all(color: c.panel, width: 1.5),
              ),
              child: Text(label, style: style, maxLines: 1),
            ),
    );
    final on = child;
    return Semantics(
      value:
          semanticLabel ??
          (n == null
              ? StudioLocalizations.of(context).newLabel
              : words.formatDecimal(n)),
      child: on == null
          ? mark
          : Stack(
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: n == null ? 2 : math.max(width / 2, width - 12),
                    top: n == null ? 2 : height / 2,
                  ),
                  child: on,
                ),
                PositionedDirectional(top: 0, end: 0, child: mark),
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('count', count, defaultValue: null));
  }
}

/// What a [StudioTag] means.
enum StudioTagTone {
  /// Nothing special, without a light.
  plain,

  /// Something active or new, with its light on.
  lit,

  /// Something wrong, with a red light.
  danger,
}

/// A short label behind glass, for a state or a category. It can't be pressed.
///
/// ```dart
/// const StudioTag(Text('On air'), tone: StudioTagTone.lit)
/// ```
class StudioTag extends StatelessWidget {
  /// A tag with [label].
  const StudioTag(
    this.label, {
    super.key,
    this.tone = StudioTagTone.plain,
    this.style,
  });

  /// Its text.
  final Widget label;

  /// What it means, which gives it its colour and light.
  final StudioTagTone tone;

  /// Its style, over [StudioComponentThemes.tag].
  ///
  /// Doesn't use `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.tag], const {});
    final ink =
        layered.foregroundColor ??
        switch (tone) {
          StudioTagTone.plain => c.onDisplay,
          // The palette's lit legend, or a display's own dark or bright figures.
          StudioTagTone.lit => c.litOnGlass,
          StudioTagTone.danger => c.redOnGlass(ratio: 4.5),
        };
    final glass = tone == StudioTagTone.plain
        ? c.displayDecoration
        : c.readoutDecoration;
    final face = layered.on(glass.copyWith(radius: theme.radiusCap + 1));
    final tag = StudioSurface(
      // A fill of the app's falls to the glass's own foot, as in 2.0.
      decoration: layered.backgroundColor == null
          ? face
          : face.copyWith(fillLow: glass.fillLow),
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: StudioSpacing.small,
              vertical: 3,
            ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tone != StudioTagTone.plain) ...[
              StudioLamp(
                on: true,
                size: 6,
                color: tone != StudioTagTone.danger
                    ? null
                    : c.litReadout
                    ? c.danger
                    : c.redOnGlass(),
              ),
              const SizedBox(width: StudioSpacing.tight + 2),
            ],
            Flexible(
              child: StudioSlotText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: layered.text(
                  theme.textTheme.caption.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return ConstrainedBox(constraints: layered.box(Size.zero), child: tag);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(EnumProperty<StudioTagTone>('tone', tone));
  }
}

/// A picture behind glass. While it loads, or without an [image], an icon
/// stands in its place.
///
/// ```dart
/// StudioMedia(image: const AssetImage('assets/cover.jpg'), semanticLabel: 'The cover: a microphone in a dark room')
/// ```
class StudioMedia extends StatelessWidget {
  /// The picture [image].
  const StudioMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.media].
  final StudioStyle? style;

  /// The picture; null shows an icon.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader.
  final String semanticLabel;

  /// The width divided by the height.
  final double aspectRatio;

  /// How the picture fills the space.
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.media,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    final standIn = Center(
      child: Icon(
        LucideIcons.image,
        size: StudioIconSizes.huge,
        color: c.onReadoutMuted,
      ),
    );
    const inset = StudioMetrics.recessInset;
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: StudioSurface(
          decoration:
              RawStyleOf([
                style,
                StudioTheme.of(context).components.media,
              ], const {}).reliefOn(
                c.recessDecoration.copyWith(
                  radius: StudioTheme.of(context).radiusDisplay,
                ),
              ),
          child: Padding(
            padding: const EdgeInsets.all(inset - 1),
            child: RawClipRRect(
              borderRadius: BorderRadius.circular(
                StudioTheme.of(context).radiusDisplay - inset + 1,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: c.readout),
                  if (image == null)
                    standIn
                  else
                    Image(
                      image: image!,
                      fit: fit,
                      frameBuilder: (context, child, frame, sync) =>
                          sync || frame != null ? child : standIn,
                      errorBuilder: (_, _, _) => standIn,
                    ),
                  // The glass: a faint sheen across its top.
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RawLinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [Color(0x1FFFFFFF), Color(0x00FFFFFF)],
                        ),
                      ),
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('aspectRatio', aspectRatio));
  }
}
