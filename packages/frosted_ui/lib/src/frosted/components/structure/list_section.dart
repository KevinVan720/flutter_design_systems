import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../chrome_metrics.dart';
import '../../parts/flush_end.dart';
import '../../theme.dart';
import 'structure.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// A card with rows of one kind, below a header with a [title] and an [aside] or a [trailing] button. With [tile] false
/// the header is on the page, above the card.
///
/// ```dart
/// FrostedListSection(title: Text('Members'), aside: Text('3 people'), rows: [row, row])
/// ```
class FrostedListSection extends StatelessWidget {
  /// A card with [rows].
  const FrostedListSection({
    required this.rows,
    this.title,
    this.aside,
    this.trailing,
    this.tile = true,
    this.timeline = false,
    this.hairlines = false,
    this.label,
    this.style,
    super.key,
  });

  /// The title; null for a card without a header.
  final Widget? title;

  /// The rows.
  final List<Widget> rows;

  /// The text at the end of the header, as "3 people".
  final Widget? aside;

  /// The button at the end of the header, as "See all".
  final Widget? trailing;

  /// Whether the header is in the card; false puts it above the card.
  final bool tile;

  /// Whether a line connects the rows, as in a timeline.
  final bool timeline;

  /// Whether there are thin lines between the rows.
  final bool hairlines;

  /// Its name for a screen reader; null for none.
  final String? label;

  /// Its style, over [FrostedComponentThemes.listSection], for its card, its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.listSection],
    child: Builder(builder: _buildPart),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final wide = FrostedBreakpoints.isWide(context);
    final pad = FrostedBreakpoints.pad(context);
    final aside = this.aside;
    final trailing = this.trailing;
    final rowGroup = FrostedRowGroup(
      timeline: timeline,
      hairlines: hairlines,
      children: rows,
    );
    // An app's outline for the tile: the chosen row's plate runs concentric
    // inside it, by the room before the plate (it bleeds past its row) and
    // the tile's side less.
    Widget inTile(EdgeInsets room) {
      final offered = FrostedPartSurface.offeredTo(context);
      final given = offered?.outlineIn(t);
      if (given == null) return rowGroup;
      final inset = offered?.padding ?? room;
      final by =
          math.max(
            0.0,
            math.min(inset.left - FrostedChromeMetrics.rowMarkBleed, inset.top),
          ) +
          frostedSideWidth(offered?.side);
      return FrostedNested(
        outline: FrostedStyleLayers.around(
          given,
          -by,
        )?.copyWith(side: BorderSide.none),
        child: rowGroup,
      );
    }

    final listRoom = EdgeInsets.symmetric(
      horizontal: pad,
      vertical: FrostedChromeMetrics.listInset,
    );
    final title = this.title;
    if (title == null) {
      return FrostedVariantCard(
        variant: FrostedCardVariant.list,
        semanticLabel: label,
        child: inTile(listRoom),
      );
    }
    if (tile || wide) {
      // .tile-h .cap { white-space: nowrap } .list-tile--h { padding-top:
      // var(--pad) } and padding-bottom 12 on the desktop.
      final asideText = aside == null
          ? null
          : frostedText(context, aside, t.textTheme.labelMedium, maxLines: 1);
      // As much under the last row's content as over the head:
      // the room the last row leaves under its words is given back.
      return FrostedVariantCard(
        variant: FrostedCardVariant.list,
        semanticLabel: label,
        padding: EdgeInsets.all(pad),
        child: FrostedFlushEnd(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FrostedCardHeader(
                title,
                trailing: trailing == null
                    ? asideText
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: FrostedSpacing.s8,
                        children: [?asideText, trailing],
                      ),
              ),
              inTile(EdgeInsets.all(pad)),
            ],
          ),
        ),
      );
    }
    // The head and its glass are `.main`'s siblings in the source: its gap
    // stands between them (the head's words stood 4 over the glass's rim).
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostedBreakpoints.gap(context),
      children: [
        FrostedSectionHeader(title, aside: aside, trailing: trailing),
        FrostedVariantCard(
          variant: FrostedCardVariant.list,
          semanticLabel: label,
          child: inTile(listRoom),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('aside', aside, defaultValue: null))
      ..add(FlagProperty('tile', value: tile, ifFalse: 'tile: false'))
      ..add(FlagProperty('timeline', value: timeline, ifTrue: 'timeline'))
      ..add(FlagProperty('hairlines', value: hairlines, ifTrue: 'hairlines'))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}
