/// What a list says while it is being searched for.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../feedback.dart';
import '../theme.dart';

/// A search on its way: a small spinner and its word.
Widget glossSearching(BuildContext context) {
  final theme = GlossTheme.of(context);
  return Padding(
    padding: const EdgeInsets.all(GlossSpacing.medium),
    child: Row(
      children: [
        const ExcludeSemantics(child: GlossSpinner(size: 16)),
        const SizedBox(width: GlossSpacing.small),
        Flexible(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.secondary,
          ),
        ),
      ],
    ),
  );
}
