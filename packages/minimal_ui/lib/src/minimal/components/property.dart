import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/menu_keys.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'menu.dart';
import 'pressable.dart';
import 'tag.dart';

/// Sizes of a property.
abstract final class _PropertyMetrics {
  static const double valueType = 13.5;
  static const double monoType = 13;
  static const double glyphColumn = 22;
  static const double labelColumn = 92;
  static const double columnGap = 6;
  static const double dot = 8;
  static const double pillPad = 9;
  static const double pillType = 12.5;
}

/// The properties of a record, such as "Status: Active", below each other with
/// lines between them.
///
/// ```dart
/// MinimalDescriptionList(properties: [MinimalProperty(icon: Icon(LucideIcons.bell), label: 'Reminder', value: '07:00', mono: true)])
/// ```
class MinimalDescriptionList extends StatelessWidget {
  /// A list of [properties].
  const MinimalDescriptionList({
    super.key,
    required this.properties,
    this.style,
  });

  /// The properties.
  final List<MinimalProperty> properties;

  /// Its style, over [MinimalComponentThemes.descriptionList]. `side` is the
  /// line above the first property. With a `backgroundColor` or a `shape` it is
  /// the border of a frame around all.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `depth` and `shadows`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.descriptionList], const {});
    return so.group(
      context,
      t,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: properties,
      ),
      own: t.rule,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalProperty>('properties', this.properties))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A property in a [MinimalDescriptionList]: an icon, a label and a value.
///
/// [onPressed] makes it a button; [items] makes it open a menu to choose the
/// value. Give only one of them.
///
/// ```dart
/// MinimalProperty(icon: Icon(LucideIcons.circleDot), label: 'Status', value: 'Active', tone: MinimalTone.success, onPressed: pickStatus)
/// ```
class MinimalProperty extends StatelessWidget {
  /// A property labelled [label].
  const MinimalProperty({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.detail,
    this.mono = false,
    this.tone,
    this.child,
    this.placeholder,
    this.semanticValue,
    this.onPressed,
    this.items,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(
         onPressed == null || items == null,
         'onPressed or items, not both',
       );

  /// The icon.
  final Widget icon;

  /// The label.
  final String label;

  /// Its style, over [MinimalComponentThemes.property]. `foregroundColor` and
  /// `textStyle` are the value's, `side` the line below the row.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The value; null shows [placeholder].
  final String? value;

  /// What a screen reader reads in place of [value] or [child].
  final String? semanticValue;

  /// A note after [value], such as `best 21d`.
  final String? detail;

  /// Whether [value] is in Geist Mono, for a number, an id or a time.
  final bool mono;

  /// The colour of a dot before [value]; null for none.
  final MinimalTone? tone;

  /// A widget in place of [value].
  final Widget? child;

  /// Shown when there is no value; [MinimalLocalizations.empty] when null.
  final String? placeholder;

  /// Called when pressed.
  final VoidCallback? onPressed;

  /// The values to choose from, in a menu. Mark the current one as selected.
  final List<MinimalMenuItem>? items;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.property], const {});
    final OutlinedBorder? face = so.shaped
        ? so.outline(t, RawCorner.small)
        : null;
    final lift = so.lift(t, null);
    // The menu opens from the value, the part that changes: on its leading
    // edge and at least as wide, as a list that opens from a field does.
    BuildContext? valueContext;
    final onPressed =
        this.onPressed ??
        _menuOpener(() => valueContext ?? context, items, label);
    final scaler = MediaQuery.textScalerOf(context);
    final type = t.bodySmall.copyWith(fontSize: _PropertyMetrics.valueType);
    final monoType = t.mono.copyWith(fontSize: _PropertyMetrics.monoType);
    final layered = so.textStyle;
    final ink = so.foregroundColor;
    final valueType = layered == null ? type : type.merge(layered);
    final valueMono = layered == null ? monoType : monoType.merge(layered);
    final shownType = mono ? valueMono : valueType;
    // A larger glyph widens its column, keeping the air the look's has.
    final glyphColumn = math.max(
      _PropertyMetrics.glyphColumn,
      (so.iconSize ?? MinimalIconSize.i18) +
          _PropertyMetrics.glyphColumn -
          MinimalIconSize.i18,
    );
    final tone = this.tone;
    final value = this.value;
    final detail = this.detail;
    final child = this.child;
    // A child with no words of our own speaks for itself.
    final childSpeaks = child != null && semanticValue == null;
    // From 160% text the value stands under its label, at the label's
    // start, rather than truncate in what the label's grown column leaves;
    // there a value with its detail may take a second line.
    final stacked = scaler.scale(10) / 10 >= MinimalChromeMetrics.rowStackScale;

    final Widget shown;
    if (child != null) {
      // A child's text prints in the value's register unless it says
      // otherwise.
      shown = DefaultTextStyle.merge(
        style: valueType.c(ink ?? t.foreground),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: child,
      );
    } else if (value == null) {
      shown = Text(
        placeholder ?? MinimalLocalizations.of(context).empty,
        style: type.c(t.mutedForeground),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else {
      final quiet = type.c(t.mutedForeground);
      shown = Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: value,
              style: ink == null ? shownType : shownType.c(ink),
            ),
            if (detail != null) ...[
              TextSpan(text: ' · ', style: quiet),
              // A data row prints the detail's figures as data too:
              // `best 21d`, the word in Geist, the figure in mono.
              for (final (i, word) in detail.split(' ').indexed) ...[
                if (i > 0) TextSpan(text: ' ', style: quiet),
                TextSpan(
                  text: word,
                  style: mono && word.contains(RegExp('[0-9]'))
                      ? monoType.c(t.mutedForeground)
                      : quiet,
                ),
              ],
            ],
          ],
        ),
        maxLines: stacked ? 2 : 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final dot = [
      if (tone != null && value != null) ...[
        _Dot(color: t.tone(tone).indicator),
        const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
      ],
    ];
    final name = minimalCapLabel(
      Text(
        label,
        style: type.c(t.mutedForeground),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    Widget lead = Row(
      mainAxisSize: stacked ? MainAxisSize.max : MainAxisSize.min,
      children: [
        SizedBox(
          width: glyphColumn,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: minimalGlyph(
              icon,
              size: so.iconSize ?? MinimalIconSize.i18,
              color: so.iconColor,
            ),
          ),
        ),
        const SizedBox.square(dimension: _PropertyMetrics.columnGap),
        if (stacked)
          Flexible(child: name)
        else ...[
          SizedBox(
            width: scaler.scale(_PropertyMetrics.labelColumn),
            child: name,
          ),
          const SizedBox.square(dimension: _PropertyMetrics.columnGap),
          ...dot,
        ],
      ],
    );
    // Our own words by their capitals; a child places its own.
    final valuePart = Builder(
      builder: (context) {
        valueContext = context;
        return child == null ? minimalCapLabel(shown) : shown;
      },
    );

    // Only the words below are announced, unless the child speaks: then
    // the label is ours and the rest is the child's.
    if (childSpeaks) lead = ExcludeSemantics(child: lead);

    Widget row = Container(
      // A row that opens its picker stands at least the tap floor (40 at a
      // finger); a pointer keeps the compact row.
      constraints: so.boxConstraints(
        BoxConstraints(
          minHeight: math.max(
            t.rowHeightCompact,
            onPressed == null ? 0 : minimalTapTargetHeight(context),
          ),
        ),
      ),
      padding: so.paddingIn(context),
      decoration: so.backgroundColor == null && lift == null && face == null
          ? null
          : minimalFrame(
              face ?? const RoundedRectangleBorder(),
              fill: so.backgroundColor,
              shadows: lift,
            ),
      // Painted over the row's foot: the label and value are centred on
      // the whole row, the rule's pixel with it.
      foregroundDecoration: BoxDecoration(
        border: Border(bottom: so.rule(t.rule)),
      ),
      child: stacked
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  lead,
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: glyphColumn + _PropertyMetrics.columnGap,
                    ),
                    child: Row(
                      children: [
                        ...dot,
                        Flexible(child: valuePart),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Row(
              children: [
                lead,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: MinimalSpacing.s4,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      heightFactor: 1,
                      child: valuePart,
                    ),
                  ),
                ),
              ],
            ),
    );

    final spoken =
        semanticValue ??
        value ??
        (child != null
            ? null
            : placeholder ?? MinimalLocalizations.of(context).empty);
    final announced = [
      label,
      ?spoken,
      if (value != null && detail != null) detail,
    ].join(', ');
    if (!childSpeaks) row = ExcludeSemantics(child: row);
    if (onPressed == null) {
      return Semantics(container: true, label: announced, child: row);
    }
    // Opening its menu, it is a menu button: Down opens it too.
    return minimalOpensOnDown(
      open: this.onPressed == null ? onPressed : null,
      child: MinimalPressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        shape: face ?? t.shapes.mark,
        style: so.press,
        // Reaching past the words, the ring stays inside the reach, clear of
        // a card's edge.
        outset: MinimalFieldMetrics.rowReach,
        focusInside: true,
        semanticLabel: announced,
        child: row,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(StringProperty('detail', detail, defaultValue: null))
      ..add(FlagProperty('mono', value: mono, ifTrue: 'mono'))
      ..add(EnumProperty<MinimalTone>('tone', tone, defaultValue: null))
      ..add(StringProperty('placeholder', placeholder, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        IterableProperty<MinimalMenuItem>('items', items, defaultValue: null),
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
      );
  }
}

/// A small button for a property of something new: it shows the value, or the
/// property's name while it has none. Put several in a [MinimalPropertyBar].
///
/// ```dart
/// MinimalPropertyPill(icon: Icon(LucideIcons.bell), label: '21:30', name: 'Reminder', mono: true, hasValue: true, onPressed: pickTime)
/// ```
class MinimalPropertyPill extends StatelessWidget {
  /// A button that says [label].
  const MinimalPropertyPill({
    super.key,
    required this.icon,
    required this.label,
    this.name,
    this.hasValue = false,
    this.mono = false,
    this.onPressed,
    this.items,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(
         onPressed == null || items == null,
         'onPressed or items, not both',
       );

  /// The icon.
  final Widget icon;

  /// Its style, over [MinimalComponentThemes.propertyPill];
  /// [WidgetState.selected] is one with a value.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The value, or the property's name while it has none.
  final String label;

  /// The property's name for a screen reader, once it has a value.
  final String? name;

  /// Whether [label] is a value; otherwise it is grey.
  final bool hasValue;

  /// Whether [label] is in Geist Mono, for a number, an id or a time.
  final bool mono;

  /// Called when pressed. Without it and without [items] the button is
  /// disabled.
  final VoidCallback? onPressed;

  /// The values to choose from, in a menu. Not together with [onPressed].
  final List<MinimalMenuItem>? items;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final onPressed =
        this.onPressed ?? _menuOpener(() => context, items, this.name ?? label);
    final so = RawStyleOf(
      [style, t.components.propertyPill],
      {
        if (hasValue) WidgetState.selected,
        if (onPressed == null) WidgetState.disabled,
      },
    );
    final outline = so.outlineOr(
      t,
      RawCorner.small,
      MinimalShapes.inset(t.shapes.small, 1),
    );
    final ink =
        so.foregroundColor ?? (hasValue ? t.foreground : t.mutedForeground);
    final type = mono
        ? t.mono.copyWith(fontSize: _PropertyMetrics.pillType).medium
        : t.control.copyWith(fontSize: _PropertyMetrics.pillType);
    final name = this.name;
    final announced = hasValue
        ? (name == null ? label : '$name, $label')
        : MinimalLocalizations.of(context).notSet(label);
    // Opening its menu, it is a menu button: Down opens it too.
    return minimalOpensOnDown(
      open: this.onPressed == null ? onPressed : null,
      child: MinimalPressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        enabled: onPressed != null,
        shape: outline,
        style: so.press,
        semanticLabel: announced,
        child: ExcludeSemantics(
          child: Container(
            constraints: so.boxConstraints(
              const BoxConstraints(minHeight: MinimalChromeMetrics.controlSm),
            ),
            padding:
                so.paddingIn(context) ??
                const EdgeInsets.symmetric(
                  horizontal: _PropertyMetrics.pillPad,
                  vertical: MinimalSpacing.s2,
                ),
            decoration: minimalFrame(
              outline,
              // A set value prints in the ink, an unset name in the muted ink;
              // neither is filled (nothing on the page is a tinted pill).
              fill: so.backgroundColor,
              side:
                  so.side ??
                  minimalLineSide(so.sideColor ?? t.border, t.hairline),
              shadows: so.lift(t, null),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                minimalGlyph(
                  icon,
                  size: so.iconSize ?? MinimalIconSize.i14,
                  color:
                      so.iconColor ??
                      (hasValue ? t.foreground : t.mutedForeground),
                ),
                const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
                Flexible(
                  child: minimalCapLabel(
                    Text(
                      label,
                      style: so.text(type, ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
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
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('label', label))
      ..add(StringProperty('name', name, defaultValue: null))
      ..add(FlagProperty('hasValue', value: hasValue, ifTrue: 'hasValue'))
      ..add(FlagProperty('mono', value: mono, ifTrue: 'mono'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        IterableProperty<MinimalMenuItem>('items', items, defaultValue: null),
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
      );
  }
}

/// A row of [MinimalPropertyPill]s, which continues on the next line when it is
/// full.
///
/// ```dart
/// MinimalPropertyBar(pills: [MinimalPropertyPill(icon: Icon(LucideIcons.repeat), label: 'Every evening', hasValue: true, onPressed: pickRepeat), MinimalPropertyPill(icon: Icon(LucideIcons.target), label: 'Goal', onPressed: pickGoal)])
/// ```
class MinimalPropertyBar extends StatelessWidget {
  /// A row of [pills].
  const MinimalPropertyBar({super.key, required this.pills});

  /// The buttons.
  final List<MinimalPropertyPill> pills;

  @override
  Widget build(BuildContext context) => RawChipGroup(
    spacing: MinimalChromeMetrics.iconGap,
    runSpacing: MinimalChromeMetrics.iconGap,
    children: pills,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<MinimalPropertyPill>('pills', pills));
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: _PropertyMetrics.dot,
    height: _PropertyMetrics.dot,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Opens [items] in a menu; null when there are none.
VoidCallback? _menuOpener(
  BuildContext Function() anchorContext,
  List<MinimalMenuItem>? items,
  String label,
) {
  if (items == null || items.isEmpty) return null;
  return () {
    final context = anchorContext();
    final box = context.findRenderObject()! as RenderBox;
    showMinimalMenu(
      context,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      items: items,
      semanticLabel: label,
    );
  };
}
