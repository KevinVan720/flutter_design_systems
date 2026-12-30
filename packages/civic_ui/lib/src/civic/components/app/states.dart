import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../empty-state/empty_state.dart';

/// Shown while a page loads, with the word "Loading".
///
/// ```dart
/// data.when(
///   loading: () => const CivicLoadingState(),
///   error: (error, _) => CivicErrorState(title: Text('Sorry, there is a problem'), message: Text('$error')),
///   data: (permits) => Column(
///     children: [for (final permit in permits) Text(permit.registration)],
///   ),
/// )
/// ```
class CivicLoadingState extends StatelessWidget {
  /// The text "Loading", or [label].
  const CivicLoadingState({super.key, this.label});

  /// The text; "Loading" in the app's language when null.
  final Widget? label;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final words =
        label ?? Text(RawWidgetsLocalizations.of(context).loadingLabel);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(CivicSpacing.s24),
        child: Semantics(
          liveRegion: true,
          child: civicText(
            words,
            context.civicText.headingS.copyWith(color: t.textSecondary),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>('label', label, defaultValue: null),
    );
  }
}

/// Shown when a page can't be loaded, with a button to try again.
///
/// ```dart
/// CivicErrorState(
///   title: Text('Sorry, the service is unavailable'),
///   message: Text('Check your connection, then try again.'),
///   onRetry: retry,
/// )
/// ```
class CivicErrorState extends StatelessWidget {
  /// A message with [title].
  const CivicErrorState({
    super.key,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
  });

  /// What went wrong, in a sentence.
  final Widget title;

  /// What the user can do.
  final Widget? message;

  /// Called to try again; null shows no button.
  final VoidCallback? onRetry;

  /// The label of the button; "Try again" in the app's language when null.
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final words = message;
    final retry = onRetry;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: CivicSpacing.s24),
        child: CivicEmptyState(
          title: title,
          announce: true,
          actions: [
            if (retry != null)
              // The page's one way on: its button, not a quiet one.
              CivicButton(
                expand: false,
                onPressed: retry,
                child: Text(
                  retryLabel ??
                      RawWidgetsLocalizations.of(context).retryButtonLabel,
                ),
              ),
          ],
          children: [?words],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry));
  }
}
