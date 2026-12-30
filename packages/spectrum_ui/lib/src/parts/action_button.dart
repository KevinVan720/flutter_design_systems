import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_group.dart';
import 'button.dart';
import 'common.dart';
import 'in_field.dart';
import 'progress.dart';

/// A tool: words, an icon or both on a grey box with small corners. Tools work
/// on what is on the page; what decides is a [SpectrumButton].
///
/// One that is [quiet] shows its box only under a pointer or a press, as in a
/// bar of many.
///
/// ```dart
/// SpectrumActionButton.icon(
///   icon: const SpectrumIcon(SpectrumIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class SpectrumActionButton extends StatelessWidget {
  /// A tool with words, and an [icon] before them if it has one.
  const SpectrumActionButton({
    super.key,
    required this.onPressed,
    required Widget this.child,
    this.onLongPress,
    this.icon,
    this.quiet,
    this.size,
    this.staticColor,
    this.pending = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  });

  /// A tool that holds one icon.
  const SpectrumActionButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required String this.semanticLabel,
    this.onLongPress,
    this.quiet,
    this.size,
    this.staticColor,
    this.pending = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : child = null;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Called on a long press; a small triangle in the corner says that there is
  /// more.
  final VoidCallback? onLongPress;

  /// The words; null for one that holds an icon alone.
  final Widget? child;

  /// An icon before them.
  final Widget? icon;

  /// Whether it shows its box only while it is used; its group's when null, and
  /// false outside one.
  final bool? quiet;

  /// How large it is; its group's when null, and medium outside one.
  final SpectrumSize? size;

  /// Its colour on a picture or a coloured ground; its group's when null.
  final SpectrumStaticColor? staticColor;

  /// Whether its work goes on.
  final bool pending;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.actionButtonStyle]: the face, its edge,
  /// the words, the icon, the corner, the padding, the least size and the
  /// cursor.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => _Tool(
    onPressed: onPressed,
    onLongPress: onLongPress,
    icon: icon,
    quiet: quiet,
    size: size,
    staticColor: staticColor,
    pending: pending,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    statesController: statesController,
    layers: [style, SpectrumTheme.of(context).actionButtonStyle],
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('quiet', quiet, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A tool that is on or off: black while it is on, or in the accent where it is
/// [emphasized].
///
/// ```dart
/// SpectrumToggleButton.icon(
///   icon: const SpectrumIcon(SpectrumIcons.pinOn),
///   semanticLabel: 'Pin',
///   isSelected: pinned,
///   onChanged: (value) => setState(() => pinned = value),
/// )
/// ```
///
/// {@category Actions}
class SpectrumToggleButton extends StatelessWidget {
  /// One with words, and an [icon] before them if it has one.
  const SpectrumToggleButton({
    super.key,
    required this.isSelected,
    required this.onChanged,
    required Widget this.child,
    this.icon,
    this.quiet,
    this.emphasized,
    this.size,
    this.staticColor,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  });

  /// One that holds an icon alone.
  const SpectrumToggleButton.icon({
    super.key,
    required this.isSelected,
    required this.onChanged,
    required Widget this.icon,
    required String this.semanticLabel,
    this.quiet,
    this.emphasized,
    this.size,
    this.staticColor,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : child = null;

  /// Whether it is on.
  final bool isSelected;

  /// Called with what it becomes; null turns it off for good.
  final ValueChanged<bool>? onChanged;

  /// The words; null for one that holds an icon alone.
  final Widget? child;

  /// An icon before them.
  final Widget? icon;

  /// Whether it shows its box only while it is on or used; its group's when
  /// null.
  final bool? quiet;

  /// Whether it is in the accent while it is on; its group's when null.
  final bool? emphasized;

  /// How large it is; its group's when null, and medium outside one.
  final SpectrumSize? size;

  /// Its colour on a picture or a coloured ground; its group's when null.
  final SpectrumStaticColor? staticColor;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.toggleButtonStyle]: the face, its edge,
  /// the words, the icon, the corner, the padding, the least size and the
  /// cursor.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => _Tool(
    onPressed: onChanged == null ? null : () => onChanged!(!isSelected),
    icon: icon,
    quiet: quiet,
    isSelected: isSelected,
    emphasized: emphasized,
    size: size,
    staticColor: staticColor,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    statesController: statesController,
    layers: [style, SpectrumTheme.of(context).toggleButtonStyle],
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isSelected', value: isSelected, ifTrue: 'on'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.onPressed,
    this.onLongPress,
    required this.child,
    required this.icon,
    required this.quiet,
    this.isSelected,
    this.emphasized,
    required this.size,
    required this.staticColor,
    this.pending = false,
    required this.focusNode,
    required this.autofocus,
    required this.semanticLabel,
    required this.statesController,
    required this.layers,
  });

  final VoidCallback? onPressed, onLongPress;
  final Widget? child, icon;
  final bool? quiet, isSelected, emphasized;
  final SpectrumSize? size;
  final SpectrumStaticColor? staticColor;
  final bool pending, autofocus;
  final FocusNode? focusNode;
  final String? semanticLabel;
  final WidgetStatesController? statesController;
  final List<SpectrumStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final group = SpectrumToolSpot.maybeOf(context);
    final press = group?.enabled ?? true ? onPressed : null;
    final own = staticColor ?? group?.staticColor;
    return RawButton(
      onPressed: press == null ? null : (pending ? () {} : press),
      onLongPress: pending || press == null ? null : onLongPress,
      selected: isSelected ?? false,
      semanticSelected: isSelected,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: pending
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: SpectrumPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) => SpectrumPressable(
        child: SpectrumPending(
          pending: pending,
          builder: (context, waits) {
            final part = SpectrumPart(context, layers, {
              ...SpectrumOpener.statesOf(context, states),
              if (waits) WidgetState.disabled,
            }, size: size ?? group?.size ?? SpectrumSize.m);
            return spectrumToolBox(
              part,
              high: SpectrumInField.heightOf(context, part.height),
              icon: icon,
              words: child,
              staticColor: own,
              corners: group?.cornersOf,
              on: isSelected ?? false,
              quiet: quiet ?? group?.quiet ?? false,
              emphasized: emphasized ?? group?.emphasized ?? false,
              more: onLongPress != null,
              waits: waits,
            );
          },
        ),
      ),
    );
  }
}

/// The box of a tool with [icon] and [words], as high as its size or [high]. Not
/// exported.
Widget spectrumToolBox(
  SpectrumPart part, {
  required Widget? icon,
  required Widget? words,
  SpectrumStaticColor? staticColor,
  BorderRadius? Function(double radius, TextDirection direction)? corners,
  bool on = false,
  bool quiet = false,
  bool emphasized = false,
  bool more = false,
  bool waits = false,
  double? high,
}) {
  final c = part.colors;
  final Color fill;
  if (part.isDisabled) {
    final rest = staticColor?[100] ?? c.gray[100];
    fill = quiet ? rest.withValues(alpha: 0) : rest;
  } else if (on) {
    final (rest, active) = staticColor != null
        ? (staticColor[800], staticColor[900])
        : emphasized
        ? c.strongFill(c.accent)
        : (c.body, c.heading);
    fill = part.isActive ? active : rest;
  } else if (part.isActive) {
    fill = staticColor?[200] ?? c.gray[200];
  } else {
    final rest = staticColor?[100] ?? c.gray[100];
    fill = quiet ? rest.withValues(alpha: 0) : rest;
  }
  final Color ink;
  if (part.isDisabled) {
    ink = staticColor?[400] ?? c.disabled;
  } else if (on) {
    ink =
        staticColor?.opposite ??
        (emphasized ? const Color(0xFFFFFFFF) : c.gray[25]);
  } else {
    ink = staticColor?[1000] ?? part.inkOwn;
  }
  final corner = switch (part.size) {
    SpectrumSize.xs || SpectrumSize.s => 3.0,
    SpectrumSize.m => 4.0,
    SpectrumSize.l => 5.0,
    SpectrumSize.xl => 6.0,
  };
  final face = spectrumLabel(
    part,
    icon: icon,
    words: words,
    style: part.text(spectrumWeight(part.words, 500), part.ink(ink)),
    iconColor: part.iconInk(ink),
    inset: words == null ? 0 : part.edge,
    high: high,
    maxLines: 1,
    ring: waits
        ? SpectrumProgressCircle(
            size: SpectrumSize.s,
            dimension: part.line,
            staticColor: staticColor,
          )
        : null,
  );
  final box = part.surface(
    SpectrumFace(
      fill: fill,
      radius: part.radius,
      corners: corners?.call(part.radius, part.direction),
    ),
    rim: !quiet,
    child: !more
        ? face
        : Stack(
            children: [
              face,
              PositionedDirectional(
                end: corner,
                bottom: corner,
                child: SpectrumMark(
                  switch (part.size) {
                    SpectrumSize.xs ||
                    SpectrumSize.s => SpectrumMarks.cornerTriangle75,
                    SpectrumSize.m => SpectrumMarks.cornerTriangle100,
                    SpectrumSize.l => SpectrumMarks.cornerTriangle200,
                    SpectrumSize.xl => SpectrumMarks.cornerTriangle300,
                  },
                  width: part.px(switch (part.size) {
                    SpectrumSize.l => 6,
                    SpectrumSize.xl => 7,
                    _ => 5,
                  }),
                  color: part.iconInk(ink),
                  directional: true,
                ),
              ),
            ],
          ),
  );
  return SpectrumRing.of(staticColor, box);
}

/// A round button with a cross that closes what it stands on.
///
/// {@category Actions}
class SpectrumCloseButton extends StatelessWidget {
  /// A cross that calls [onPressed].
  const SpectrumCloseButton({
    super.key,
    required this.onPressed,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// How large it is.
  final SpectrumSize size;

  /// Its colour on a picture or a coloured ground.
  final SpectrumStaticColor? staticColor;

  /// What a screen reader says; the localized "Close" when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its look over [SpectrumThemeData.actionButtonStyle]: the face, the cross
  /// and the cursor.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [
      style,
      spectrumItemStyle(SpectrumTheme.of(context).actionButtonStyle),
    ];
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel:
          semanticLabel ?? RawWidgetsLocalizations.of(context).closeButtonLabel,
      mouseCursor: SpectrumPart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states, size: size);
        final own = staticColor;
        final over = own?[200] ?? part.colors.gray[200];
        final ink = part.isDisabled
            ? (own?[400] ?? part.colors.disabled)
            : (own?[1000] ?? part.inkOwn);
        final (mark, wide) = switch (size) {
          SpectrumSize.xs || SpectrumSize.s => (SpectrumMarks.cross200, 10.0),
          SpectrumSize.m => (SpectrumMarks.cross300, 12.0),
          SpectrumSize.l => (SpectrumMarks.cross400, 12.0),
          SpectrumSize.xl => (SpectrumMarks.cross500, 14.0),
        };
        final box = SpectrumPressable(
          child: part.surface(
            SpectrumFace(
              fill: part.isActive ? over : over.withValues(alpha: 0),
              radius: double.infinity,
            ),
            child: SizedBox.square(
              dimension: part.height,
              child: Center(
                child: SpectrumMark(
                  mark,
                  width: part.px(wide),
                  color: part.iconInk(ink),
                ),
              ),
            ),
          ),
        );
        return SpectrumRing.of(own, box);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumSize>('size', size))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}
