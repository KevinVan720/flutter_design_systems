import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'common.dart';
import 'menu.dart';

/// A page in a [SpectrumBreadcrumbs].
///
/// {@category Navigation}
@immutable
class SpectrumCrumb {
  /// A page with [label].
  const SpectrumCrumb({required this.label, this.onPressed});

  /// The label.
  final String label;

  /// Called when pressed; null for the current page, which is no link.
  final VoidCallback? onPressed;
}

/// Links to the pages above the current one.
///
/// It is always one line. When there is no space for all pages, or there are
/// more than four, the first ones are in a menu.
///
/// ```dart
/// SpectrumBreadcrumbs(
///   crumbs: [
///     SpectrumCrumb(label: 'Projects', onPressed: openProjects),
///     const SpectrumCrumb(label: 'Harbour film'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class SpectrumBreadcrumbs extends StatelessWidget {
  /// Links to [crumbs].
  const SpectrumBreadcrumbs({
    super.key,
    required this.crumbs,
    this.size = SpectrumSize.m,
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// The pages, from the first page down to the current one.
  final List<SpectrumCrumb> crumbs;

  /// The size of the text.
  final SpectrumSize size;

  /// Whether the links can be pressed.
  final bool enabled;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the links, over [SpectrumThemeData.linkStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `padding` and `minimumSize`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: LayoutBuilder(
      builder: (context, room) {
        final part = SpectrumPart(context, const [], const {}, size: size);
        final from = _first(context, part, room.maxWidth);
        final gap = part.px(size == SpectrumSize.l ? 9 : 6);
        return Padding(
          // The menu's button starts at the row's edge.
          padding: EdgeInsetsDirectional.only(start: from > 0 ? 0 : gap),
          child: SizedBox(
            height: part.heightOf(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: gap,
              children: [
                if (from > 0) _menu(context, part, from, gap),
                for (var i = from; i < crumbs.length; i++)
                  // The last one gives way where even it has no room.
                  if (i == crumbs.length - 1)
                    Flexible(child: _crumb(context, i))
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: _apart(part),
                      children: [_crumb(context, i), _next(part)],
                    ),
              ],
            ),
          ),
        );
      },
    ),
  );

  // The first step that shows: those before it are in the menu.
  int _first(BuildContext context, SpectrumPart part, double room) {
    final last = crumbs.length - 1;
    final painter = TextPainter(
      textDirection: part.direction,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    double wide(int i) {
      painter
        ..text = TextSpan(text: crumbs[i].label, style: _words(part, i == last))
        ..layout();
      return painter.width.ceilToDouble();
    }

    final gap = part.px(size == SpectrumSize.l ? 9 : 6);
    final between = _apart(part) + _mark(part) + gap;
    var left = room - gap;
    var from = last;
    if (last < 0) return 0;
    left -= wide(last);
    while (from > 0) {
      // A menu takes a place of its own, and one of the four.
      final menu = from == 1 ? 0 : part.height + between;
      final shown = last - from + 2 + (from == 1 ? 0 : 1);
      final next = left - wide(from - 1) - between;
      if (shown > 4 || next - menu < 0) break;
      left = next;
      from--;
    }
    painter.dispose();
    return from;
  }

  double _mark(SpectrumPart part) => part.px(10);

  // The room between a step and the arrow after it.
  double _apart(SpectrumPart part) => math.max(6.86, part.px(6));

  TextStyle _words(SpectrumPart part, bool here) =>
      here ? spectrumWeight(part.words, 700) : part.words;

  Widget _next(SpectrumPart part) => IgnorePointer(
    child: ExcludeSemantics(
      child: SpectrumMark(
        SpectrumMarks.chevron100,
        width: _mark(part),
        color: enabled ? part.colors.body : part.colors.disabled,
        directional: true,
      ),
    ),
  );

  Widget _menu(BuildContext context, SpectrumPart part, int from, double gap) =>
      Padding(
        padding: EdgeInsetsDirectional.only(end: gap),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SpectrumMenu(
              entries: [
                for (final crumb in crumbs.take(from))
                  SpectrumMenuEntry(
                    label: crumb.label,
                    onPressed: crumb.onPressed,
                  ),
              ],
              builder: (context, anchor) => SpectrumActionButton.icon(
                quiet: true,
                size: size,
                onPressed: enabled ? anchor.toggle : null,
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .showMenuTooltip,
                icon: const SpectrumIcon(SpectrumIcons.folder),
              ),
            ),
            _next(part),
          ],
        ),
      );

  Widget _crumb(BuildContext context, int index) {
    final crumb = crumbs[index];
    final here = index == crumbs.length - 1;
    final layers = [style, SpectrumTheme.of(context).linkStyle];
    if (here || crumb.onPressed == null) {
      final part = SpectrumPart(context, layers, {
        if (!enabled) WidgetState.disabled,
      }, size: size);
      return Semantics(
        selected: here,
        child: Text(
          crumb.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: part.text(_words(part, here), part.ink(part.inkOwn)),
        ),
      );
    }
    return RawTapTargetScope(
      // An arrow stands as far from a short step as from a long one.
      targets: RawTapTargets.of(context).inLine,
      child: RawButton(
        role: RawButtonRole.link,
        onPressed: enabled ? crumb.onPressed : null,
        mouseCursor: SpectrumPart.cursor(
          layers,
          enabled: enabled,
          isLink: true,
        ),
        builder: (context, states, _) {
          final part = SpectrumPart(context, layers, states, size: size);
          final c = part.colors;
          final ink = part.ink(
            part.isDisabled ? c.disabled : part.step(c.gray, 700),
          );
          final lined = part.isHovered || part.isFocused;
          return SpectrumPressable(
            child: part.surface(
              SpectrumFace(
                fill: c.base.withValues(alpha: 0),
                radius: part.corners.box,
              ),
              sinks: false,
              child: Text(
                crumb.label,
                maxLines: 1,
                style: part
                    .text(part.words, ink)
                    .copyWith(
                      decoration: lined
                          ? TextDecoration.underline
                          : TextDecoration.none,
                      decorationColor: ink,
                    ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('crumbs', crumbs.length))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
