/// What a list shows during a search.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../feedback.dart';
import '../theme.dart';

/// A small spinner with the word for searching.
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
