import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart' show weSide;
import 'ring.dart';
import 'select.dart';

/// What a list says while its choices are on their way. Not exported.
Widget weOptionsLoading(BuildContext context) {
  final theme = WeTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: weSide, vertical: 12),
    child: Row(
      children: [
        ExcludeSemantics(child: WeRing(size: 20, color: theme.colors.inkMuted)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
          ),
        ),
      ],
    ),
  );
}

/// What a list says when its choices did not come, with a row that asks for
/// them again. Not exported.
Widget weOptionsFailed(
  BuildContext context,
  RawSearchError error, {
  WeStyle? style,
}) {
  final theme = WeTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: weSide, vertical: 12),
        child: Text(
          words.searchFailedMessage,
          style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
        ),
      ),
      // The focus stays in the field: the arrow keys come here from there.
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: error.retry,
            child: WeMenuRow(
              label: Text(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.focused},
              lined: true,
              style: style,
            ),
          ),
        ),
      ),
    ],
  );
}
