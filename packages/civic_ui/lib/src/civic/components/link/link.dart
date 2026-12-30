import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/link_face.dart';
import '../../parts/link_target.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A text link. With a [url] it is a link to that address, for a screen reader
/// and the browser too; with only [onPressed] it is a button that looks like a
/// link.
///
/// ```dart
/// CivicLink(
///   url: Uri.parse('/guidance/permit-zones'),
///   onPressed: () => router.go('/guidance/permit-zones'),
///   child: const Text('Read the guidance on permit zones'),
/// )
/// ```
class CivicLink extends StatelessWidget {
  /// A link in the action colour.
  const CivicLink({
    super.key,
    this.onPressed,
    required this.child,
    this.url,
    this.semanticLabel,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _ink = false;

  /// A link in the text colour, such as in a footer.
  const CivicLink.quiet({
    super.key,
    this.onPressed,
    required this.child,
    this.url,
    this.semanticLabel,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _ink = true;

  final bool _ink;

  /// Called when pressed. When null, a press opens [url]; without a [url] too,
  /// the link is disabled.
  final VoidCallback? onPressed;

  /// Where it goes: a web address, or a route of the app such as
  /// `Uri.parse('/permits')`.
  ///
  /// A press opens it unless [onPressed] is set. On the web, Cmd or Ctrl or a
  /// middle click opens it in a new tab.
  final Uri? url;

  /// The text.
  final Widget child;

  /// The name for a screen reader; [child] when null. Set it when the text
  /// isn't clear alone, such as "Change your name" for "Change".
  final String? semanticLabel;

  /// The text style, over the theme's. Its colour replaces the link's.
  final TextStyle? textStyle;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// {@macro civic.statesController}
  final WidgetStatesController? statesController;

  /// Its style, over [CivicThemeData.linkStyle].
  ///
  /// Uses only `foreground`, `padding`, `textStyle`, `iconSize` and
  /// `tapTargetSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    // The focus plate hugs the words, as a public service's link focus
    // does, however wide the column it stands in.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: _link(context),
    );
  }

  Widget _link(BuildContext context) {
    final address = url;
    if (address == null) {
      // A link that only runs a callback is a button to a screen reader:
      // on the web an anchor with no address is read as plain words.
      return _pressable(context, onPressed, link: false);
    }
    return CivicLinkTarget(
      url: address,
      onPressed: onPressed,
      builder: (context, press) => _pressable(context, press, link: true),
    );
  }

  Widget _pressable(
    BuildContext context,
    VoidCallback? onPressed, {
    required bool link,
  }) {
    return RawTapTargetPadding(
      minSize: civicTapTarget(
        context,
        RawStyleOf([style, context.civicTheme.linkStyle], const {}),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        role: link
            ? RawButtonRole.link
            : onPressed != null
            ? RawButtonRole.button
            : RawButtonRole.none,
        semanticLabel: semanticLabel,
        excludeSemantics: semanticLabel != null,
        mouseCursor: onPressed == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        builder: (context, states, _) => CivicLinkText(
          states: states,
          quiet: _ink,
          textStyle: textStyle,
          style: style,
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('quiet', value: _ink, ifTrue: 'quiet'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Uri>('url', url, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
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
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A link back to the page before, above a page's heading. In an app use
/// [CivicTopBar.autoLeading] instead.
///
/// ```dart
/// CivicBackLink(onPressed: () => Navigator.of(context).maybePop())
/// ```
class CivicBackLink extends StatelessWidget {
  /// A link back.
  const CivicBackLink({
    super.key,
    required this.onPressed,
    this.label,
    this.focusNode,
    this.style,
  });

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The text; "Back" in the app's language when null.
  final Widget? label;

  /// Its style, over [CivicThemeData.backLinkStyle].
  ///
  /// Uses only `foreground` and `textStyle`.
  final CivicStyle? style;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.backLinkStyle], const {});
    final words =
        label ?? Text(RawWidgetsLocalizations.of(context).backButtonTooltip);
    return CivicLink.quiet(
      onPressed: onPressed,
      focusNode: focusNode,
      textStyle: context.civicText.bodySmall
          .copyWith(color: so.foregroundColor ?? t.textPrimary)
          .merge(so.textStyle),
      semanticLabel: civicTextOf(words),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s4,
        children: [
          const CivicGlyph(RawGlyph.back, size: 18, applyTextScaling: true),
          Flexible(child: words),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
