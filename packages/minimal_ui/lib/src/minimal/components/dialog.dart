import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/button_paint.dart';
import '../helpers/cap_label.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';

export 'package:ui_core/ui_core.dart' show RawDialogAction;

/// A dialog that asks something, with a button to confirm and one to cancel.
/// Open it with [showMinimalDialog]: it returns true or false, or null when it
/// was closed without an answer.
///
/// For more than two answers use [actions]. A [MinimalDialog] in the page
/// itself is a card, and its buttons only call [onConfirm] and [onCancel].
///
/// ```dart
/// final sure = await showMinimalDialog<bool>(context, builder: (context) => const MinimalDialog(title: Text('Delete habit?'), message: Text('Its history goes too.'), confirmLabel: Text('Delete'), cancelLabel: Text('Keep'), destructive: true));
/// ```
class MinimalDialog extends StatelessWidget {
  /// A dialog that asks [title].
  const MinimalDialog({
    super.key,
    required this.title,
    this.message,
    this.confirmLabel,
    this.cancelLabel,
    this.destructive = false,
    this.onConfirm,
    this.onCancel,
    this.actions,
    this.autofocus,
    this.elevated,
    this.style,
  }) : assert(
         actions == null ||
             (confirmLabel == null &&
                 cancelLabel == null &&
                 onConfirm == null &&
                 onCancel == null &&
                 !destructive),
         'Give actions, or the confirm and the cancel, not both.',
       );

  /// The question.
  final Widget title;

  /// What confirming does, in one or two sentences.
  final Widget? message;

  /// The label of the confirm button; [MinimalLocalizations.ok] when null.
  final Widget? confirmLabel;

  /// The label of the cancel button; null leaves the button out.
  final Widget? cancelLabel;

  /// Whether confirming deletes something: the confirm button is red, and an
  /// open dialog starts with the focus on the cancel button.
  final bool destructive;

  /// Called by the confirm button. In the page itself, null disables the
  /// button.
  final VoidCallback? onConfirm;

  /// Called by the cancel button.
  final VoidCallback? onCancel;

  /// The answers, in place of the confirm and cancel buttons: the one that
  /// cancels first, the main one last. In an open dialog each closes it itself,
  /// with `Navigator.pop(context, answer)`.
  final List<RawDialogAction>? actions;

  /// Whether a dialog in the page itself takes the focus when it first appears;
  /// Enter then confirms. An open dialog always takes it.
  final bool? autofocus;

  /// Whether it has a shadow; when null, only an open dialog has one.
  final bool? elevated;

  /// Its style, over [MinimalComponentThemes.dialog]. `textStyle` is the
  /// title's.
  ///
  /// Doesn't use `foregroundColor`, `iconSize` and `overlayColor`.
  final MinimalStyle? style;

  /// Its width on a tablet or a desktop. On a phone it is as wide as the
  /// screen, with a margin.
  static const double maxWidth = 340;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final message = this.message;
    final cancelLabel = this.cancelLabel;
    final actions = this.actions;
    final raised = _RaisedDialog.of(context);
    final elevated = this.elevated ?? raised;
    final autofocus = this.autofocus ?? false;
    // Raised, a button answers the route after its own callback.
    VoidCallback? answer(VoidCallback? callback, bool value) => raised
        ? () {
            callback?.call();
            Navigator.of(context).pop(value);
          }
        : callback;
    final confirm = answer(onConfirm, true);
    final cancel = answer(onCancel, false);
    final confirmWords =
        confirmLabel ?? Text(MinimalLocalizations.of(context).ok);
    final screen = MediaQuery.sizeOf(context).width;
    final width = screen < MinimalLayout.compact
        ? screen - 2 * MinimalChromeMetrics.gutter
        : math.min(maxWidth, screen - 2 * MinimalChromeMetrics.gutter);

    // The dialog floats over the scrim like a sheet card, so it takes the
    // theme's sheet corner.
    final so = RawStyleOf([style, t.components.dialog], const {});
    // The card's width: its own, or a style's `minimumSize`, `fixedSize`
    // and `maximumSize`, never past the page's gutters; its height as they
    // hold it.
    final across = math.min(
      so.boxSize(Size(width, 0)).width,
      screen - 2 * MinimalChromeMetrics.gutter,
    );
    final box = so
        .boxConstraints(BoxConstraints.tightFor(width: across))
        .copyWith(minWidth: across, maxWidth: across);
    final shape = so.outline(t, RawCorner.large);
    final rim = so.borderSide(t.border, t.borderWidth);
    final fill = so.backgroundColor ?? t.card;
    // What stands inside the rim: the shape drawn the rim's width in.
    final within = MinimalShapes.inset(shape, rim.width);
    final rounded = within is RoundedRectangleBorder;
    final pad = (so.paddingIn(context) ?? MinimalInsets.all16).resolve(
      Directionality.of(context),
    );
    final type = so.textStyle;
    final heading = minimalText(
      title,
      style: type == null ? t.h3 : t.h3.merge(type),
    );
    final words = message == null
        ? null
        : minimalText(message, style: t.bodySmall.c(t.mutedForeground));
    // The floating action bar's band: small buttons on 10 px of air, their
    // outer edge on the question's own inset (one inner edge), on the
    // card's own ground under a rule: no second, grey ground.
    Widget band(Widget actions) => Container(
      padding: EdgeInsets.fromLTRB(
        pad.left,
        MinimalChromeMetrics.actionBarPad,
        pad.right,
        MinimalChromeMetrics.actionBarPad,
      ),
      decoration: BoxDecoration(
        border: Border(top: t.rule),
        // The band sits inside the card's rim.
        borderRadius: within is RoundedRectangleBorder
            ? _foot(within.borderRadius)
            : null,
      ),
      child: MinimalBackgroundFill(fill: fill, child: actions),
    );
    Widget card(Widget body) => Container(
      constraints: box,
      decoration: minimalFrame(
        shape,
        fill: fill,
        side: rim,
        shadows: so.lift(t, elevated ? t.shadowLg : null),
      ),
      // A rounded card rounds its band; any other outline clips it.
      child: MinimalBackgroundFill(
        fill: fill,
        child: rounded ? body : minimalClip(within, child: body),
      ),
    );

    final answers =
        actions ??
        [
          if (cancelLabel != null)
            RawDialogAction(
              label: minimalSlotText(cancelLabel) ?? '',
              labelWidget: cancelLabel,
              onPressed: cancel,
            ),
          RawDialogAction(
            label: minimalSlotText(confirmWords) ?? '',
            labelWidget: confirmWords,
            onPressed: confirm,
            isDefaultAction: !destructive,
            isDestructiveAction: destructive,
          ),
        ];

    if (raised) {
      // ui_core lays the question out and holds the focus: on the safe
      // answer as it opens, Tab kept inside, Enter or Space pressing the
      // focused answer. The words scroll between the title and the band
      // when they run long.
      MinimalButtonTone toneOf(RawDialogAction action) =>
          action.isDestructiveAction
          ? MinimalButtonTone.destructive
          : action.isDefaultAction
          ? MinimalButtonTone.primary
          : MinimalButtonTone.secondary;
      return RawAlertDialog(
        // ui_core's title is its name; the look draws the widget.
        title: minimalSlotText(title) ?? '',
        titleBuilder: (context, _) => Padding(
          padding: EdgeInsets.fromLTRB(
            pad.left,
            pad.top,
            pad.right,
            words == null ? pad.bottom : 0,
          ),
          child: heading,
        ),
        content: words == null
            ? null
            : Padding(
                padding: EdgeInsets.fromLTRB(
                  pad.left,
                  MinimalSpacing.s4,
                  pad.right,
                  pad.bottom,
                ),
                child: words,
              ),
        actions: answers,
        actionBuilder: (context, action, details) {
          final paint = MinimalButtonPaint.of(
            context,
            tone: toneOf(action),
            scale: MinimalButtonScale.small,
          );
          final states = {
            ...details.states,
            if (!action.enabled) WidgetState.disabled,
          };
          // A button's face, its press wash and its ring as its pressable
          // lays them, in the target a finger reaches, under the arrow as
          // every Minimal button is.
          return MouseRegion(
            cursor: SystemMouseCursors.basic,
            child: RawTapTargetPadding(
              minSize: minimalRaisedTarget(context, so.tapTargetSize),
              child: Opacity(
                opacity: action.enabled ? 1 : t.disabledOpacity,
                child: paint.box(
                  context,
                  states,
                  foregroundDecoration: minimalStateLayer(
                    t,
                    paint.rest.shape ?? t.shapes.small,
                    states,
                    backgroundColor: paint.rest.backgroundColor ?? paint.bg,
                    foregroundColor: paint.rest.foregroundColor ?? paint.fg,
                    gapColor: fill,
                  ),
                  content: (so, ink) => Align(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: minimalCapLabel(
                      minimalText(
                        action.labelWidget ?? Text(action.label),
                        style: so.text(paint.type, ink),
                        maxLines: 2,
                        softWrap: true,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        actionsBuilder: (context, details, actions) => band(actions),
        frameBuilder: (context, details, dialog) => card(dialog),
        // showMinimalDialog stands it on the page's gutter, inside the
        // safe area.
        insetPadding: EdgeInsets.zero,
        constraints: box,
        actionSpacing: MinimalSpacing.s8,
        stackedActionSpacing: MinimalSpacing.s8,
      );
    }

    final Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: pad,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              if (words != null) ...[
                const SizedBox.square(dimension: MinimalSpacing.s4),
                words,
              ],
            ],
          ),
        ),
        // In a row at the end; when they don't share a line, stacked as wide
        // as the card, the last given (the main one) on top, as a raised
        // card's are.
        band(
          RawActionBar(
            spacing: MinimalSpacing.s8,
            overflowSpacing: MinimalSpacing.s8,
            children: [
              for (final action in answers)
                MinimalButton(
                  size: MinimalButtonSize.small,
                  variant: action.isDestructiveAction
                      ? MinimalButtonVariant.destructive
                      : action.isDefaultAction
                      ? MinimalButtonVariant.primary
                      : MinimalButtonVariant.secondary,
                  onPressed: action.onPressed,
                  // The card's `tapTargetSize` raises its answers' targets.
                  style: so.tapTargetSize == null
                      ? null
                      : MinimalStyle(tapTargetSize: so.tapTargetSize),
                  child: action.labelWidget ?? Text(action.label),
                ),
            ],
          ),
        ),
      ],
    );

    // In place, Enter answers the question when the card itself has the
    // focus (a focused button answers for itself); a card standing in a
    // page is no route of its own.
    final enter = actions == null
        ? confirm
        : actions.where((a) => a.isDefaultAction).firstOrNull?.onPressed;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Focus(
        autofocus: autofocus,
        // Focus rests on the card for Enter's sake, but Tab passes it: a
        // stop there would show nothing.
        skipTraversal: true,
        onKeyEvent: (node, event) {
          final key =
              event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.numpadEnter;
          if (enter == null || !key || !node.hasPrimaryFocus) {
            return KeyEventResult.ignored;
          }
          if (event is KeyDownEvent) enter();
          return KeyEventResult.handled;
        },
        child: card(body),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'confirmLabel',
          confirmLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'cancelLabel',
          cancelLabel,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>(
          'actions',
          actions?.map((a) => a.label),
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty('destructive', value: destructive, ifTrue: 'destructive'),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onConfirm', onConfirm))
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel))
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: null),
      )
      ..add(DiagnosticsProperty<bool>('elevated', elevated, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The bottom corners of [radius].
BorderRadiusGeometry _foot(BorderRadiusGeometry radius) {
  final r = radius.resolve(TextDirection.ltr);
  return BorderRadius.only(
    bottomLeft: r.bottomLeft,
    bottomRight: r.bottomRight,
  );
}

/// Opens the dialog that [builder] returns and waits for its answer; null when
/// it was closed without one.
///
/// Set [isAlert] for a question that needs an answer: a tap outside then
/// doesn't close it. [barrierDismissible] decides that by itself.
///
/// ```dart
/// final sure = await showMinimalDialog<bool>(context, isAlert: true, builder: (context) => const MinimalDialog(title: Text('Archive habit?'), confirmLabel: Text('Archive'), cancelLabel: Text('Keep'))) ?? false;
/// ```
Future<T?> showMinimalDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isAlert = false,
  bool? barrierDismissible,
  bool useRootNavigator = true,
}) {
  final t = context.minimalTheme;
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  // The root navigator may stand above the page's own scopes (a preview
  // mounts its host under the navigator), so the tokens travel with it.
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(
    RawModalDialogRoute<T>(
      motion: const RawMotion.spring(
        dampingRatio: MinimalChromeMetrics.routeDamping,
        stiffness: MinimalChromeMetrics.dialogStiffness,
      ),
      isAlert: isAlert,
      barrierColor: t.overlay,
      barrierDismissible: barrierDismissible,
      barrierLabel: MinimalLocalizations.of(context).dismiss,
      builder: (dialogContext, details) => themes.wrap(
        AnimatedBuilder(
          animation: details.animation,
          builder: (context, child) => Opacity(
            opacity: details.animation.value.clamp(0.0, 1.0),
            child: child,
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: MinimalInsets.gutter,
                child: _RaisedDialog(child: Builder(builder: builder)),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Tells a [MinimalDialog] that it was opened with [showMinimalDialog].
class _RaisedDialog extends InheritedWidget {
  const _RaisedDialog({required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_RaisedDialog>() != null;

  @override
  bool updateShouldNotify(_RaisedDialog oldWidget) => false;
}
