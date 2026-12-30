/// Timelines and lists of terms with their values.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../shape.dart';
import '../spacing.dart';
import '../theme.dart';
import 'lists.dart';
import '../parts/child_widgets.dart';
import '../parts/corners.dart';
import '../parts/part_style.dart';
import '../parts/style_layers.dart';
import '../component_themes.dart';

/// One event of an [ExpressiveTimeline].
class ExpressiveTimelineEntry {
  /// An event with [title].
  const ExpressiveTimelineEntry({
    required this.title,
    this.time,
    this.description,
    this.icon,
  });

  /// The title.
  final Widget title;

  /// The time or the date.
  final Widget? time;

  /// More about it, below the title.
  final Widget? description;

  /// The icon of its mark; a dot when null.
  final Widget? icon;
}

/// A list of events in the order of time, such as the history of an order.
///
/// ```dart
/// ExpressiveTimeline(currentStep: 1, entries: [ExpressiveTimelineEntry(title: Text('Order placed'), time: Text('09:12')), ExpressiveTimelineEntry(title: Text('Shipped'), time: Text('14:40'))])
/// ```
class ExpressiveTimeline extends StatelessWidget {
  /// A timeline of [entries].
  const ExpressiveTimeline({
    required this.entries,
    this.currentStep,
    this.style,
    super.key,
  }) : assert(
         currentStep == null || currentStep >= 0,
         'currentStep counts from 0',
       );

  /// The events, in order.
  final List<ExpressiveTimelineEntry> entries;

  /// The index of the event where things are now, whose mark stands out.
  final int? currentStep;

  /// Its style, over [ExpressiveThemeData.timelineTheme].
  ///
  /// `textStyle` and `foregroundColor` are for the titles, `outline` for the
  /// line, and `backgroundColor` for the mark of [currentStep]. Uses only these
  /// and `side`, `shape`, `corners`, `padding` and `borderRadius`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final own = ExpressivePartStyle(t.timelineTheme, style);
    const line = 1.0;
    // The markers grow with the text they stand beside.
    final side = MediaQuery.textScalerOf(context).scale(ExpressiveSpacing.s24);
    // A style's padding: the room round the whole timeline.
    final padding = own.padding;
    final Widget list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < entries.length; i++)
          MergeSemantics(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    width: side,
                    child: Column(
                      children: <Widget>[
                        SizedBox(
                          height: side,
                          child: Center(
                            child: _marker(
                              context,
                              entries[i],
                              current: i == currentStep,
                              own: own,
                              side: side,
                            ),
                          ),
                        ),
                        if (i < entries.length - 1)
                          Expanded(
                            child: Center(
                              child: SizedBox(
                                width: line,
                                child: ColoredBox(
                                  color: own.outline ?? c.outlineVariant,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: ExpressiveSpacing.s16),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < entries.length - 1
                            ? ExpressiveSpacing.s20
                            : 0,
                      ),
                      child: _text(context, entries[i], own, side),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
    return padding == null ? list : Padding(padding: padding, child: list);
  }

  Widget _marker(
    BuildContext context,
    ExpressiveTimelineEntry entry, {
    required bool current,
    required ExpressivePartStyle own,
    required double side,
  }) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final glyph = entry.icon;
    final currentMark = own.background ?? c.primary;
    // Each marker in a style's outline (shape, radius or corners) and its
    // side.
    final layered = t.timelineTheme.layeredUnder(style);
    final marker = expressiveOutline(
      t,
      layered,
      own.states,
      t.shapes.corner(ExpressiveCorner.full),
    ).copyWith(side: own.side ?? BorderSide.none);
    if (glyph == null) {
      return SizedBox.square(
        dimension: ExpressiveSpacing.s8,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: current ? currentMark : own.outline ?? c.outlineVariant,
            shape: marker,
          ),
        ),
      );
    }
    return SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: current ? currentMark : c.secondaryContainer,
          shape: marker,
        ),
        child: Center(
          child: ExcludeSemantics(
            child: expressivePlainIconChild(
              glyph,
              size: side * ExpressiveSpacing.s16 / ExpressiveSpacing.s24,
              color: current ? c.onPrimary : c.onSecondaryContainer,
            ),
          ),
        ),
      ),
    );
  }

  Widget _text(
    BuildContext context,
    ExpressiveTimelineEntry entry,
    ExpressivePartStyle own,
    double side,
  ) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final time = entry.time;
    final description = entry.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: side),
          child: SizedBox(
            width: double.infinity,
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.start,
              spacing: ExpressiveSpacing.s8,
              children: [
                expressiveTextChild(
                  entry.title,
                  style: own.text(t.type.titleSmall, color: c.onSurface),
                ),
                if (time != null)
                  expressiveTextChild(
                    time,
                    style: t.type.labelMedium.copyWith(
                      color: c.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (description != null)
          expressiveTextChild(
            description,
            style: t.type.bodyMedium.copyWith(color: c.onSurfaceVariant),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveTimelineEntry>('entries', entries))
      ..add(IntProperty('currentStep', currentStep, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A term and its value, in an [ExpressiveDescriptionList].
class ExpressiveDescriptionItem {
  /// The term [term] with [value].
  const ExpressiveDescriptionItem(this.term, this.value);

  /// The term.
  final Widget term;

  /// The value.
  final Widget value;
}

/// Terms with their values, such as the details of an order.
///
/// In a narrow place the value is below its term.
///
/// ```dart
/// ExpressiveDescriptionList(items: [ExpressiveDescriptionItem(Text('Order'), Text('#4821')), ExpressiveDescriptionItem(Text('Placed'), Text('14 March'))])
/// ```
class ExpressiveDescriptionList extends StatelessWidget {
  /// A list of [items].
  const ExpressiveDescriptionList({
    required this.items,
    this.dividers = true,
    this.style,
    super.key,
  });

  /// The style of the values, over [ExpressiveThemeData.descriptionListTheme].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final ExpressiveComponentThemeData? style;

  /// The labels and values, in order.
  final List<ExpressiveDescriptionItem> items;

  /// Whether there are lines between the rows.
  final bool dividers;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final own = ExpressivePartStyle(t.descriptionListTheme, style);
    final termStyle = t.type.labelLarge.copyWith(color: c.onSurfaceVariant);
    final valueStyle = own.text(t.type.bodyLarge, color: c.onSurface);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        Widget row(ExpressiveDescriptionItem item) => MergeSemantics(
          child: Padding(
            padding:
                own.padding ??
                const EdgeInsets.symmetric(vertical: ExpressiveSpacing.s12),
            child: wide
                // The term on the value's first baseline, as a label
                // and its text share a line.
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Expanded(
                        child: expressiveTextChild(item.term, style: termStyle),
                      ),
                      const SizedBox(width: ExpressiveSpacing.s16),
                      Expanded(
                        flex: 2,
                        child: expressiveTextChild(
                          item.value,
                          style: valueStyle,
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      expressiveTextChild(item.term, style: termStyle),
                      const SizedBox(height: ExpressiveSpacing.s2),
                      expressiveTextChild(item.value, style: valueStyle),
                    ],
                  ),
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var i = 0; i < items.length; i++) ...<Widget>[
              if (i > 0 && dividers) const ExpressiveDivider(),
              row(items[i]),
            ],
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveDescriptionItem>('items', items))
      ..add(DiagnosticsProperty<bool>('dividers', dividers, defaultValue: true))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
