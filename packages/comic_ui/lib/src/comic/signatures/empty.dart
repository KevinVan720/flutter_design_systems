import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import '../parts/style_guard.dart';

import '../heads.dart';
import '../theme.dart';
import '../parts/content.dart';
import '../knobs.dart' show ComicSpace;

/// A page or a section with nothing in it yet, with an optional button to add
/// something.
///
/// ```dart
/// ComicEmptyState(title: Text('All caught up'), body: Text('No new messages.'))
/// ```
class ComicEmptyState extends StatelessWidget {
  /// An empty page with [title].
  const ComicEmptyState({
    super.key,
    this.style,
    required this.title,
    this.body,
    this.art,
    this.action,
  });

  /// Its style, over [ComicComponentThemes.emptyStateStyle].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// What is missing, such as "No plans yet".
  final Widget title;

  /// More text under the title, such as how something gets here.
  final Widget? body;

  /// Something above the title, such as an icon or a `ComicThought`.
  final Widget? art;

  /// A button below, as to add the first item.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.emptyStateStyle], const {});
    final said = comicTextOf(title);
    return comicSized(
      look,
      Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              vertical: ComicSpace.gap,
              horizontal: ComicSpace.near,
            ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (art != null) ...[
              art!,
              const SizedBox(height: ComicSpace.close),
            ],
            // A Text title is lettered in Comic's display face; any other widget stands as given.
            if (said == null)
              DefaultTextStyle.merge(
                style: comicTextStyle(t.type.title, look),
                textAlign: TextAlign.center,
                child: title,
              )
            else
              Semantics(
                label: said,
                excludeSemantics: true,
                child: ComicLetters(
                  said,
                  style:
                      look.textStyle?.copyWith(color: look.foregroundColor) ??
                      (look.foregroundColor == null
                          ? null
                          : TextStyle(color: look.foregroundColor)),
                  textAlign: TextAlign.center,
                ),
              ),
            if (body != null) ...[
              const SizedBox(height: ComicSpace.close),
              comicText(
                body!,
                comicTextStyle(t.type.small, look),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: ComicSpace.gap),
              action!,
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('body', body, defaultValue: null));
  }
}
