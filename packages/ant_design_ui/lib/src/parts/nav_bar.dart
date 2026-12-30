import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'way_back.dart';

/// The bar over a page: its name in the middle, a way back before it and what
/// can be done after it. On a computer the name stands at the start.
///
/// It keeps clear of the window's top and is as wide as its place.
///
/// ```dart
/// AntNavBar(
///   title: const Text('Tasks'),
///   actions: [
///     AntNavBarAction(
///       icon: const AntIcon(AntIcons.plusOutlined),
///       semanticLabel: 'New task',
///       onPressed: add,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class AntNavBar extends StatelessWidget {
  /// A bar that says [title].
  const AntNavBar({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.backLabel,
    this.line = false,
    this.style,
  });

  /// The page's name.
  final Widget? title;

  /// A quiet line under the name.
  final Widget? subtitle;

  /// What stands before the name, in place of the way back.
  final Widget? leading;

  /// What can be done, at the bar's end.
  final List<Widget> actions;

  /// Whether a page that can go back has an arrow that does it.
  final bool automaticallyImplyLeading;

  /// Words beside that arrow.
  final Widget? backLabel;

  /// Whether a line is under it.
  final bool line;

  /// Its look over [AntThemeData.navBarStyle]: the ground, the line, the name,
  /// the icons and the padding.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).navBarStyle,
    ], const {});
    final c = part.colors;
    final phone = part.isMobile;
    final ink = part.ink(c.text);
    final back =
        leading ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? _Back(label: backLabel)
            : null);
    final name = title;
    final words = name == null
        ? null
        : Semantics(
            header: true,
            child: DefaultTextStyle(
              style: part.text(
                phone
                    ? part.type.heading4.copyWith(
                        fontWeight: FontWeight.w400,
                        height: antOwnLine,
                      )
                    : part.type.heading4,
                ink,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: phone ? TextAlign.center : TextAlign.start,
              child: name,
            ),
          );
    final more = subtitle;
    final middle = more == null
        ? words
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: phone
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              ?words,
              DefaultTextStyle(
                style: phone
                    ? part.type.small.copyWith(
                        fontSize: part.type.small.fontSize! * 11 / 13,
                        height: 1.2,
                        color: c.textTertiary,
                      )
                    : part.type.base.copyWith(color: c.textTertiary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: more,
              ),
            ],
          );
    final scale = MediaQuery.textScalerOf(context).scale(18) / 18;
    final bar = part.surface(
      AntFace(fill: c.container, radius: 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: line
              ? Border(
                  bottom: BorderSide(
                    color: phone ? c.border : c.borderSecondary,
                  ),
                )
              : null,
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(horizontal: phone ? 12 : part.metrics.lg),
            ),
            child: SizedBox(
              height: (phone ? 45 : 56) * (scale > 1 ? scale : 1),
              child: IconTheme.merge(
                data: IconThemeData(
                  color: part.iconInk(ink),
                  size: part.look.iconSize ?? (phone ? 24 : 16),
                ),
                child: DefaultTextStyle(
                  style: part.type.base.copyWith(color: ink),
                  child: NavigationToolbar(
                    middleSpacing: phone ? 12 : (back == null ? 0 : 8),
                    centerMiddle: phone,
                    leading: back == null
                        ? null
                        : Center(widthFactor: 1, child: back),
                    middle: middle,
                    trailing: actions.isEmpty
                        ? null
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: phone ? 8 : part.metrics.xs,
                            children: actions,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // A bar without its arrow by the app's word: the app leads back itself.
    return AntLeadsBack(
      leads: back != null || !automaticallyImplyLeading,
      child: bar,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(FlagProperty('line', value: line, ifTrue: 'line'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Back extends StatelessWidget {
  const _Back({required this.label});

  final Widget? label;

  @override
  Widget build(BuildContext context) {
    final phone = AntTheme.of(context).isMobile;
    return AntNavBarAction(
      icon: phone
          ? const AntIcon(AntMarks.left)
          : const AntIcon(AntIcons.arrowLeftOutlined),
      label: label,
      semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.maybePop(context),
    );
  }
}

/// An icon to press in an [AntNavBar].
///
/// {@category Navigation}
class AntNavBarAction extends StatelessWidget {
  /// The button [icon], called [semanticLabel].
  const AntNavBarAction({
    super.key,
    required this.icon,
    this.label,
    required this.semanticLabel,
    required this.onPressed,
    this.focusNode,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// Words beside it.
  final Widget? label;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its look over [AntThemeData.navBarStyle]: the icon and the words.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, antItemStyle(AntTheme.of(context).navBarStyle)];
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      focusNode: focusNode,
      mouseCursor: AntPart.cursor(layers, enabled: onPressed != null),
      builder: (context, given, _) {
        final part = AntPart(context, layers, given);
        final c = part.colors;
        final phone = part.isMobile;
        final ink = part.ink(part.isDisabled ? c.textQuaternary : c.text);
        final fill = phone
            ? c.fill.withValues(alpha: 0)
            : part.isPressed
            ? c.fill
            : c.fillSecondary.withValues(alpha: part.isHovered ? null : 0);
        final words = label;
        return AntPressable(
          child: part.surface(
            AntFace(fill: fill, radius: part.corners.base),
            child: Opacity(
              opacity: phone && part.isPressed ? 0.5 : 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: phone ? 0 : part.metrics.controlHeight,
                  minHeight: phone ? 0 : part.metrics.controlHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.all(phone && words == null ? 4 : 0),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: AntWords(
                      style: part.text(part.type.base, ink),
                      icon: part.iconInk(ink),
                      iconSize: part.look.iconSize ?? (phone ? 24 : 16),
                      child: words == null
                          ? icon
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 4,
                              children: [icon, words],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}
