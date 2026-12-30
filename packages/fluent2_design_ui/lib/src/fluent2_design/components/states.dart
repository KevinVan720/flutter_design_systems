import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../icons.dart';
import '../localizations.dart';
import '../parts/well.dart';
import '../theme.dart';
import 'button/button.dart';
import 'feedback/spinner.dart';

import 'package:ui_core/ui_core.dart';

import '../styled.dart';
import 'icon/icon.dart';
import '../parts/words.dart';

/// A spinner with a text in the middle of a page while its content loads.
///
/// ```dart
/// Fluent2LoadingState(message: Text('Loading files'))
/// ```
class Fluent2LoadingState extends StatelessWidget {
  /// A spinner with [message] below it.
  const Fluent2LoadingState({this.message, this.style, super.key});

  /// The text; "Loading" in the app's language when null.
  final Widget? message;

  /// Its style, over [Fluent2ComponentThemes.statusView], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Fluent2Spacing.xxl),
      child: Fluent2Spinner(
        label:
            message ?? Text(RawWidgetsLocalizations.of(context).loadingLabel),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties.add(
      fluent2WidgetProperty('message', message, defaultValue: null),
    );
  }
}

/// The icon, the title, the text and the button, centred.
class _Centred extends StatelessWidget {
  const _Centred({
    required this.glyph,
    required this.glyphColor,
    required this.disc,
    required this.title,
    this.body,
    this.act,
  });

  final Widget glyph;
  final Color glyphColor;
  final Color disc;
  final Widget title;
  final Widget? body;
  final Widget? act;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(t.spacing.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: Fluent2ChromeMetrics.stateWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: _disc,
                  height: _disc,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: disc,
                    shape: BoxShape.circle,
                  ),
                  child: fluent2IconSlot(
                    glyph,
                    size: Fluent2ChromeMetrics.stateGlyph,
                    color: glyphColor,
                    active: true,
                  ),
                ),
              ),
              const SizedBox(height: Fluent2ChromeMetrics.stateGap),
              Semantics(
                header: true,
                child: fluent2Text(
                  title,
                  textAlign: TextAlign.center,
                  style: t.subtitle1,
                ),
              ),
              if (body != null) ...[
                SizedBox(height: t.spacing.xs),
                fluent2Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: t.body1.c(t.textSecondary),
                ),
              ],
              if (act != null) ...[SizedBox(height: t.spacing.xl), act!],
            ],
          ),
        ),
      ),
    );
  }
}

/// What a page shows when its content couldn't be loaded, with a button to try again.
///
/// ```dart
/// Fluent2ErrorState(title: Text("Couldn't load your files"), message: Text('Check your connection, then try again.'), onRetry: reload)
/// ```
class Fluent2ErrorState extends StatelessWidget {
  /// An error with [title].
  const Fluent2ErrorState({
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.style,
    super.key,
  });

  /// What went wrong, in one line.
  final Widget title;

  /// What the user can do about it.
  final Widget? message;

  /// Called when "Try again" is pressed; null shows no button.
  final VoidCallback? onRetry;

  /// The label of the button; "Try again" in the app's language when null.
  final Widget? retryLabel;

  /// Its style, over [Fluent2ComponentThemes.statusView], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final retry = onRetry;
    return _Centred(
      glyph: const Fluent2Icon(Fluent2Icons.errorCircle),
      glyphColor: t.danger,
      disc: t.colors.statusDangerBackground1,
      title: title,
      body: message,
      act: retry == null
          ? null
          : Fluent2Button(
              icon: const Fluent2Icon(Fluent2Icons.arrowClockwise),
              onPressed: retry,
              child:
                  retryLabel ?? Text(Fluent2Localizations.of(context).tryAgain),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title))
      ..add(fluent2WidgetProperty('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onRetry', onRetry))
      ..add(
        fluent2WidgetProperty('retryLabel', retryLabel, defaultValue: null),
      );
  }
}

/// What a [Fluent2StatusView] shows.
enum Fluent2StatusKind {
  /// It is loading.
  loading,

  /// It failed.
  error,

  /// It worked.
  success,
}

/// What a page shows while it loads, when it failed or when it is done, with a title, a text and a button. For a page
/// without content yet, use [Fluent2EmptyState].
///
/// ```dart
/// Fluent2StatusView.success(title: Text('Invitation sent'), message: Text('Sam will get an email.'))
/// ```
class Fluent2StatusView extends StatelessWidget {
  /// A view for [kind].
  const Fluent2StatusView({
    this.style,
    super.key,
    required this.kind,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// A spinner with [message]; "Loading" in the app's language when null.
  const Fluent2StatusView.loading({this.style, super.key, this.message})
    : kind = Fluent2StatusKind.loading,
      title = null,
      actionLabel = null,
      onAction = null;

  /// An error, with a button to try again when [onAction] is set.
  const Fluent2StatusView.error({
    this.style,
    super.key,
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : kind = Fluent2StatusKind.error;

  /// A success, with a button when [actionLabel] and [onAction] are set.
  const Fluent2StatusView.success({
    this.style,
    super.key,
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : kind = Fluent2StatusKind.success;

  /// What it shows.
  final Fluent2StatusKind kind;

  /// The title. Not shown while loading.
  final Widget? title;

  /// The text under the title.
  final Widget? message;

  /// The label of the button. When null, an error has "Try again" and a success has no button.
  final Widget? actionLabel;

  /// Called when the button is pressed; null shows none.
  final VoidCallback? onAction;

  /// Its style, over [Fluent2ComponentThemes.statusView], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final words = Fluent2Localizations.of(context);
    final act = onAction;
    switch (kind) {
      case Fluent2StatusKind.loading:
        return Fluent2LoadingState(
          message:
              message ?? Text(RawWidgetsLocalizations.of(context).loadingLabel),
        );
      case Fluent2StatusKind.error:
        return Fluent2ErrorState(
          title: title ?? const Text(''),
          message: message,
          onRetry: act,
          retryLabel: actionLabel ?? Text(words.tryAgain),
        );
      case Fluent2StatusKind.success:
        return _Centred(
          glyph: const Fluent2Icon(Fluent2Icons.checkmarkCircle),
          glyphColor: t.colors.statusSuccessForeground1,
          disc: t.colors.statusSuccessBackground1,
          title: title ?? const Text(''),
          body: message,
          act: act == null || actionLabel == null
              ? null
              : Fluent2Button(onPressed: act, child: actionLabel!),
        );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<Fluent2StatusKind>('kind', kind))
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(fluent2WidgetProperty('message', message, defaultValue: null))
      ..add(
        fluent2WidgetProperty('actionLabel', actionLabel, defaultValue: null),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction));
  }
}

/// What a page shows when there is nothing in it yet, with a button to add something.
///
/// ```dart
/// Fluent2EmptyState(title: Text('No files yet'), body: Text('Files you upload or share appear here.'), icon: Fluent2Icon(Fluent2Icons.folder), actionLabel: Text('Upload'), actionIcon: Fluent2Icon(Fluent2Icons.arrowUpload), onAction: upload)
/// ```
class Fluent2EmptyState extends StatelessWidget {
  /// An empty page with [title].
  const Fluent2EmptyState({
    required this.title,
    this.body,
    this.icon = const Fluent2Icon(Fluent2Icons.documentText),
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionKey,
    this.style,
    super.key,
  });

  /// What is empty, in one line.
  final Widget title;

  /// What the user can do about it.
  final Widget? body;

  /// The icon above the title.
  final Widget icon;

  /// The label of the button; null shows none.
  final Widget? actionLabel;

  /// The icon of the button.
  final Widget? actionIcon;

  /// Called when the button is pressed; null disables it.
  final VoidCallback? onAction;

  /// The key of the button, as for a test.
  final Key? actionKey;

  /// Its style, over [Fluent2ComponentThemes.statusView], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final label = actionLabel;
    return _Centred(
      glyph: icon,
      glyphColor: t.colors.brandForeground2,
      disc: fluent2BrandWell(t),
      title: title,
      body: body,
      act: label == null
          ? null
          : Fluent2Button(
              key: actionKey,
              icon: actionIcon,
              appearance: Fluent2ButtonAppearance.primary,
              onPressed: onAction,
              child: label,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title))
      ..add(fluent2WidgetProperty('body', body, defaultValue: null))
      ..add(
        fluent2WidgetProperty(
          'icon',
          icon,
          defaultValue: Fluent2Icons.documentText,
        ),
      )
      ..add(
        fluent2WidgetProperty('actionLabel', actionLabel, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('actionIcon', actionIcon, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction))
      ..add(
        DiagnosticsProperty<Key>('actionKey', actionKey, defaultValue: null),
      );
  }
}

/// The size of the circle behind the icon.
const double _disc = 88;
