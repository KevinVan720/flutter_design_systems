import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/fit_words.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A message for a list or a page that has nothing to show, such as "No
/// applications yet".
///
/// ```dart
/// CivicEmptyState(
///   title: Text('No applications yet'),
///   actions: [
///     CivicButton(onPressed: apply, child: const Text('Apply for a permit')),
///   ],
///   children: [const Text('When you apply for a permit it will show here.')],
/// )
/// ```
class CivicEmptyState extends StatelessWidget {
  /// A message with [title].
  const CivicEmptyState({
    super.key,
    required this.title,
    this.children = const [],
    this.actions = const [],
    this.announce = false,
    this.isPageHeading = false,
    this.style,
  });

  /// The message, in a sentence.
  final Widget title;

  /// What it means and what to try.
  final List<Widget> children;

  /// Buttons and links for what the user can do.
  final List<Widget> actions;

  /// Whether a screen reader says [title] when it appears, such as when a
  /// search finds nothing.
  final bool announce;

  /// Whether [title] is the heading of the page.
  final bool isPageHeading;

  /// Its style, over [CivicThemeData.emptyStateStyle].
  ///
  /// Uses only `foreground`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = context.civicText;
    final so = RawStyleOf([
      style,
      context.civicTheme.emptyStateStyle,
    ], const {});
    // A live region: a screen reader hears it as it appears.
    final heading = Semantics(
      header: true,
      liveRegion: announce,
      // At a large text size the heading wraps between words, never
      // inside one, as the page's own heading does.
      child: civicFitSlot(
        title,
        style: (isPageHeading ? text.headingXL : text.headingM)
            .copyWith(color: so.foregroundColor)
            .merge(so.textStyle),
        // A section's heading grows as far as the reader's words do.
        most: isPageHeading ? CivicLayout.headingScaleMost : double.infinity,
      ),
    );
    return civicSized(
      so,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          heading,
          for (final child in children) ...[
            const SizedBox(height: CivicSpacing.s16),
            DefaultTextStyle.merge(style: text.body, child: child),
          ],
          // The actions stand off the words as a page's Continue does.
          for (final (i, action) in actions.indexed) ...[
            SizedBox(height: i == 0 ? CivicSpacing.s32 : CivicSpacing.s16),
            Align(alignment: AlignmentDirectional.centerStart, child: action),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(FlagProperty('announce', value: announce, ifTrue: 'announce'))
      ..add(
        FlagProperty(
          'isPageHeading',
          value: isPageHeading,
          ifTrue: 'page heading',
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
