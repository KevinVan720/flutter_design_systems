/// Badges for icons and destinations, and tags.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import '../component_themes.dart';
import '../elevation.dart';
import '../parts/badge_anchor.dart';
import '../parts/cap_label.dart';
import '../internal/tokens/badge_tokens.g.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/chips_tokens.g.dart';
import '../spacing.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import 'feedback.dart' show ExpressiveTone;
import '../parts/child_widgets.dart';

/// A small red dot, or a short [label] such as a number, at the corner of
/// [child] or alone.
class ExpressiveBadge extends StatelessWidget {
  /// A dot, or a badge with [label].
  const ExpressiveBadge({
    this.label,
    this.semanticLabel,
    this.style,
    this.child,
    super.key,
  }) : countLabel = null,
       _count = null,
       _max = defaultMax;

  /// A badge with the number [count]. Above [max] it shows that number and a
  /// plus.
  const ExpressiveBadge.count(
    int count, {
    int max = defaultMax,
    this.semanticLabel,
    this.style,
    this.child,
    super.key,
  }) : assert(count >= 0, 'a badge counts from 0'),
       label = null,
       countLabel = count > max ? '$max+' : '$count',
       _count = count,
       _max = max;

  /// The number as text; null for a dot or a badge with a [label].
  final String? countLabel;

  final int? _count;
  final int _max;

  /// Its style, over [ExpressiveThemeData.badgeTheme].
  ///
  /// Also uses `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// What the badge is on; null shows the badge alone.
  final Widget? child;

  /// The largest number that is shown as it is.
  static const int defaultMax = 999;

  /// The label; null for a dot.
  final Widget? label;

  /// What a screen reader reads, such as "3 new messages"; when null, the
  /// label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    final face = _face(context);
    return child == null
        ? face
        : ExpressiveBadgeAnchor(badge: face, child: child);
  }

  Widget _face(BuildContext context) {
    final t = context.expressiveTheme;
    final count = _count;
    final digits = RawWidgetsLocalizations.of(context);
    final label =
        this.label ??
        (count == null
            ? null
            : Text(
                count > _max
                    ? '${digits.formatDecimal(_max)}+'
                    : digits.formatDecimal(count),
              ));
    final resolved = t.badgeTheme.layeredUnder(style);
    const states = <WidgetState>{};
    if (label == null) {
      final minimum = resolved.minimumSize?.resolve(states);
      return Semantics(
        label: semanticLabel,
        child: SizedBox(
          width: minimum?.width ?? ExpressiveBadgeTokens.size,
          height: minimum?.height ?? ExpressiveBadgeTokens.size,
          child: ExpressiveSurface(
            style: style,
            componentStyle: t.badgeTheme,
            shape: const CircleBorder(),
            color: t.colors.role(ExpressiveBadgeTokens.color),
            child: const SizedBox(),
          ),
        ),
      );
    }
    // The count's side padding grows with its text, so the full corners
    // (ExpressiveBadgeTokens.LargeShape) still clear a scaled label.
    final side =
        ExpressiveBadgeBehavior.contentHorizontalPadding *
        math.max(1.0, MediaQuery.textScalerOf(context).scale(16) / 16);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: t.density.width(
            ExpressiveBadgeTokens.largeSize,
            minimum: 0,
          ),
          minHeight: t.density.height(
            ExpressiveBadgeTokens.largeSize,
            minimum: 0,
          ),
        ),
        child: ExpressiveSurface(
          style: style,
          // A count's tiny pill already uses the minimum safe side padding;
          // compact density cannot remove it.
          componentStyle: ExpressiveComponentThemeData(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: side),
            ),
          ).layeredUnder(t.badgeTheme),
          shape: t.shapes.full,
          color: t.colors.role(ExpressiveBadgeTokens.largeColor),
          contentColor: t.colors.role(
            ExpressiveBadgeTokens.largeLabelTextColor,
          ),
          padding: EdgeInsets.symmetric(horizontal: side),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              expressiveCapLabel(
                expressiveTextChild(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: t.type
                      .of(ExpressiveBadgeTokens.largeLabelTextFont)
                      .merge(resolved.textStyle?.resolve(states))
                      .copyWith(
                        color:
                            resolved.foregroundColor?.resolve(states) ??
                            t.colors.role(
                              ExpressiveBadgeTokens.largeLabelTextColor,
                            ),
                      ),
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
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('countLabel', countLabel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A small label for a fact about something, such as "New". It can't be
/// pressed; for that use an `ExpressiveChip`.
///
/// ```dart
/// ExpressiveTag(Text('New'), tone: ExpressiveTone.primary)
/// ```
class ExpressiveTag extends StatelessWidget {
  /// A tag labelled [label].
  const ExpressiveTag(
    this.label, {
    this.tone = ExpressiveTone.neutral,
    this.icon,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.badgeTheme].
  final ExpressiveComponentThemeData? style;

  /// The label.
  final Widget label;

  /// Its colour.
  final ExpressiveTone tone;

  /// An icon before the label.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    // The neutral tag is outlined (Material's outlined chip): no palette's
    // grey container can then match it. The filled tones wear their own
    // containers, the primary the palette's own.
    final (container, content) = switch (tone) {
      ExpressiveTone.neutral => (
        c.surfaceContainerHighest.withValues(alpha: 0),
        c.onSurfaceVariant,
      ),
      ExpressiveTone.primary => (c.primaryContainer, c.onPrimaryContainer),
      ExpressiveTone.error => (c.errorContainer, c.onErrorContainer),
      ExpressiveTone.success => (
        t.status.success.container,
        t.status.success.onContainer,
      ),
      ExpressiveTone.warning => (
        t.status.warning.container,
        t.status.warning.onContainer,
      ),
    };
    final glyph = icon;
    final resolved = t.badgeTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final ink = resolved.foregroundColor?.resolve(states) ?? content;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: t.density.height(ExpressiveChipsTokens.height),
      ),
      child: ExpressiveSurface(
        style: style,
        componentStyle: t.badgeTheme,
        shape: t.shapes.of(ExpressiveChipsTokens.pressedShape),
        color: container,
        contentColor: content,
        side: tone == ExpressiveTone.neutral
            ? BorderSide(color: c.outlineVariant)
            : BorderSide.none,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ExpressiveSpacing.s12,
          vertical: ExpressiveSpacing.s4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (glyph != null) ...[
              ExcludeSemantics(
                child: expressiveIconChild(
                  glyph,
                  size:
                      resolved.iconSize?.resolve(states) ??
                      ExpressiveChipsTokens.leadingIconSize,
                  color: ink,
                ),
              ),
              const SizedBox(width: ExpressiveSpacing.s8),
            ],
            Flexible(
              child: expressiveTextChild(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.type
                    .of(ExpressiveChipsTokens.labelText)
                    .merge(resolved.textStyle?.resolve(states))
                    .copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        EnumProperty<ExpressiveTone>(
          'tone',
          tone,
          defaultValue: ExpressiveTone.neutral,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null));
  }
}
