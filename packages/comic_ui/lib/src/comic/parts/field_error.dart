import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../knobs.dart' show ComicSpace;
import '../theme.dart';

/// [child] with an error text below it.
///
/// With [ownSize] it keeps its own width. [mergeSemantics] is false for a group
/// whose controls are read one by one.
Widget comicErrorField({
  required Widget child,
  required String? errorText,
  bool enabled = true,
  bool ownSize = false,
  bool? mergeSemantics,
}) {
  return RawInputDecorator(
    errorText: errorText == null || errorText.isEmpty ? null : errorText,
    isError: errorText != null,
    enabled: enabled,
    mergeSemantics: mergeSemantics,
    builder: (context, parts) {
      final t = ComicTheme.of(context);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: ownSize
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.stretch,
        children: [
          comicFieldTrouble(error: parts.isError, child: parts.control),
          if (parts.error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: ComicSpace.close),
              child: DefaultTextStyle.merge(
                style: t.type.small.copyWith(color: t.colors.tones.danger),
                child: error,
              ),
            ),
        ],
      );
    },
    child: child,
  );
}
