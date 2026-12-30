import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawShellInsets;

import '../../parts/frame_scope.dart';
import '../../theme.dart';
import '../scaffold/scaffold.dart';

/// A page: a [topBar] and the [body] with margins, at most
/// [CivicThemeData.measure] wide. It scrolls when it is long.
///
/// For a page with a heading and a button, use [CivicScaffold] with a
/// [CivicPageBody].
///
/// ```dart
/// CivicScreen(
///   topBar: CivicTopBar(
///     title: Text('Your permit'),
///     leading: CivicTopBar.autoLeading(context),
///   ),
///   body: const Column(
///     crossAxisAlignment: CrossAxisAlignment.stretch,
///     children: [CivicPageHeading(Text('Your permit'))],
///   ),
/// )
/// ```
class CivicScreen extends StatelessWidget {
  /// A page with [body].
  const CivicScreen({
    super.key,
    required this.body,
    this.topBar,
    this.scroll = true,
    this.fullBleed = false,
    this.skipLinkLabel,
  });

  /// The page's content.
  final Widget body;

  /// The bar at the top, usually a [CivicTopBar]; null shows none.
  final Widget? topBar;

  /// Whether the page scrolls. Set it to false when [body] scrolls by itself.
  final bool scroll;

  /// Whether [body] fills the page without margins, such as a map. It must then
  /// scroll by itself.
  final bool fullBleed;

  /// The label of a link that jumps over the navigation to the content, for the
  /// keyboard and screen readers. It shows only with the focus; null leaves it
  /// out.
  final String? skipLinkLabel;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final margin = CivicLayout.marginFor(width);
    // The column starts in line with the top bar's words: at the margin
    // beside the places, where a centred frame starts without them.
    final start = CivicFrameScope.besideNavigationOf(context)
        ? margin
        : CivicLayout.frameInset(
            width,
            frame: CivicFrameScope.pageWidthOf(context),
          );
    // And ends where the frame ends: the bar's actions' line.
    final end = CivicFrameScope.endOf(context, width);
    final bar = topBar;
    // Under a bar the page starts at the bar's foot; with none, under the
    // device's top edge.
    final top = bar == null ? insets.top : 0.0;
    final foot = math.max(insets.bottom, RawShellInsets.of(context));
    Widget column(Widget child) => Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.civicTheme.measure),
        child: child,
      ),
    );
    final Widget content = fullBleed
        ? Padding(
            padding: EdgeInsets.only(
              top: top,
              bottom: RawShellInsets.of(context),
            ),
            child: body,
          )
        : scroll
        ? SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              start,
              top + CivicSpacing.s32,
              end,
              foot + CivicSpacing.s64,
            ),
            child: column(body),
          )
        : Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              start,
              top + CivicSpacing.s32,
              end,
              foot,
            ),
            child: column(body),
          );
    return CivicScaffold(
      topBar: bar,
      skipLinkLabel: skipLinkLabel,
      body: content,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifFalse: 'body scrolls'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'full bleed'))
      ..add(StringProperty('skipLinkLabel', skipLinkLabel, defaultValue: null));
  }
}
