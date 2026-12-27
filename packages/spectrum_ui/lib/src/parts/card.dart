import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';

/// How a [SpectrumCard] stands on the page.
///
/// {@category Containers}
enum SpectrumCardVariant {
  /// White, over the page.
  primary,

  /// A shade nearer to the page.
  secondary,

  /// Only an edge.
  tertiary,

  /// No box: the picture has the corners, the words stand on the page.
  quiet,
}

/// How much room a [SpectrumCard] leaves round its words.
///
/// {@category Containers}
enum SpectrumCardDensity {
  /// Little.
  compact([6, 8, 12, 16, 20]),

  /// The usual.
  regular([8, 12, 16, 20, 24]),

  /// Much.
  spacious([12, 16, 20, 24, 28]);

  const SpectrumCardDensity(this._room);

  final List<double> _room;
}

/// Something to open or to choose: a picture, a title, a line about it, and
/// what can be done with it.
///
/// It is as wide as its [size] says unless what holds it gives it a width, as
/// a grid does. With an [onPressed] the whole card is one button; with an
/// [onSelectedChanged] it can be chosen, with a box on its corner.
///
/// ```dart
/// SpectrumCard(
///   preview: Image.asset('assets/harbour.jpg', fit: BoxFit.cover),
///   title: const Text('Harbour film'),
///   description: const Text('Six minutes, for the museum'),
///   onPressed: open,
/// )
/// ```
///
/// {@category Containers}
class SpectrumCard extends StatelessWidget {
  /// A card about [title].
  const SpectrumCard({
    super.key,
    this.preview,
    this.previewAspectRatio = 3 / 2,
    this.title,
    this.description,
    this.menu,
    this.footer,
    this.child,
    this.size = SpectrumSize.m,
    this.density = SpectrumCardDensity.regular,
    this.variant = SpectrumCardVariant.primary,
    this.onPressed,
    this.isSelected = false,
    this.onSelectedChanged,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// A picture over its whole width.
  final Widget? preview;

  /// The shape of the [preview]; its own height when null.
  final double? previewAspectRatio;

  /// Its name.
  final Widget? title;

  /// A line or two about it.
  final Widget? description;

  /// A button at the end of the title's line, usually a menu.
  final Widget? menu;

  /// What stands at its foot: when it was made, a button.
  final Widget? footer;

  /// Anything else, under the words.
  final Widget? child;

  /// How large it is.
  final SpectrumSize size;

  /// How much room it leaves round its words.
  final SpectrumCardDensity density;

  /// How it stands on the page.
  final SpectrumCardVariant variant;

  /// Called on a press; null for a card that is not pressed.
  final VoidCallback? onPressed;

  /// Whether it is chosen.
  final bool isSelected;

  /// Called with whether it is chosen, as its box is pressed, or the card
  /// itself where it has no [onPressed].
  final ValueChanged<bool>? onSelectedChanged;

  /// What a screen reader says in place of its words.
  final String? semanticLabel;

  /// Its focus where it is pressed; its own when null.
  final FocusNode? focusNode;

  /// Its states where it is pressed, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.cardStyle]: the box, its edge, the
  /// words, the corner and the padding.
  final SpectrumStyle? style;

  bool get _isQuiet => variant == SpectrumCardVariant.quiet;

  static const List<double> _widths = [112, 192, 240, 320, 400];

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).cardStyle];
    final choose = onSelectedChanged;
    final press =
        onPressed ?? (choose == null ? null : () => choose(!isSelected));
    final width =
        _widths[size.index] * SpectrumTheme.of(context).textTheme.scale.factor;
    if (press == null) {
      return ConstrainedBox(
        constraints: BoxConstraints.tightFor(width: width),
        child: Semantics(
          container: true,
          label: semanticLabel,
          child: _face(
            context,
            SpectrumPart(context, layers, {
              if (isSelected) WidgetState.selected,
            }, size: size),
          ),
        ),
      );
    }
    final chooses = choose != null && onPressed == null;
    return ConstrainedBox(
      constraints: BoxConstraints.tightFor(width: width),
      child: RawButton(
        onPressed: press,
        role: chooses ? RawButtonRole.checkbox : RawButtonRole.button,
        checked: chooses ? isSelected : null,
        selected: isSelected,
        semanticSelected: chooses || choose == null ? null : isSelected,
        semanticLabel: semanticLabel,
        // What can be pressed on it is reached apart from it.
        mergeSemantics:
            child == null &&
            menu == null &&
            footer == null &&
            (choose == null || chooses),
        focusNode: focusNode,
        statesController: statesController,
        mouseCursor: SpectrumPart.cursor(layers),
        builder: (context, states, _) =>
            _face(context, SpectrumPart(context, layers, states, size: size)),
      ),
    );
  }

  Widget _face(BuildContext context, SpectrumPart part) {
    final c = part.colors;
    final room = density._room[size.index];
    final lifted = part.isActive || part.isSelected;
    final radius = switch (size) {
      SpectrumSize.xs || SpectrumSize.s => part.corners.card * 0.8,
      _ => part.corners.card,
    };
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(radius);
    final elevation = lifted
        ? SpectrumElevation.elevated
        : SpectrumElevation.emphasized;

    Widget? picture;
    if (preview case final own?) {
      final ratio = previewAspectRatio;
      picture = ratio == null
          ? SizedBox(width: double.infinity, child: own)
          : AspectRatio(aspectRatio: ratio, child: own);
      if (_isQuiet) {
        picture = part.surface(
          SpectrumFace(
            fill: c.gray[100].withValues(alpha: 0),
            corners: corners,
            elevation: lifted
                ? SpectrumElevation.elevated
                : SpectrumElevation.none,
          ),
          child: _marked(
            context,
            part,
            corners,
            ClipRRect(borderRadius: corners, child: picture),
          ),
        );
      }
    }

    final words = _words(part, room);
    final inner = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?picture,
        if (words != null)
          Padding(
            padding: part.padding(
              EdgeInsets.fromLTRB(
                _isQuiet ? 0 : room,
                picture == null && _isQuiet ? 0 : room,
                _isQuiet ? 0 : room,
                _isQuiet ? 0 : room,
              ),
            ),
            child: words,
          ),
      ],
    );
    if (_isQuiet) return inner;

    final tertiary = variant == SpectrumCardVariant.tertiary;
    return part.surface(
      SpectrumFace(
        fill: switch (variant) {
          SpectrumCardVariant.primary => c.layer2,
          SpectrumCardVariant.secondary => c.layer1,
          _ => c.base.withValues(alpha: 0),
        },
        line: tertiary && !part.isSelected
            ? c.gray[part.isActive ? 200 : 100]
            : null,
        lineWidth: 2,
        lineOutside: true,
        corners: corners,
        elevation: tertiary ? SpectrumElevation.none : elevation,
      ),
      child: _marked(
        context,
        part,
        corners,
        ClipRRect(borderRadius: corners, child: inner),
      ),
    );
  }

  // [child] with the edge of what is chosen over it, and the box to choose it.
  Widget _marked(
    BuildContext context,
    SpectrumPart part,
    BorderRadius corners,
    Widget child,
  ) {
    final choose = onSelectedChanged;
    if (choose == null && !isSelected) return child;
    final c = part.colors;
    final room = density._room[size.index];
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: SpectrumSurface(
              face: SpectrumFace(
                line: c.gray[1000].withValues(alpha: isSelected ? null : 0),
                lineWidth: 2,
                corners: corners,
              ),
            ),
          ),
        ),
        if (choose != null)
          PositionedDirectional(
            top: room,
            start: room,
            child: SpectrumSurface(
              face: SpectrumFace(
                fill: c.base.withValues(alpha: 0.6),
                radius: part.corners.control,
                elevation: SpectrumElevation.emphasized,
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: onPressed == null
                    ? spectrumCheckFace(
                        SpectrumPart(context, const [], {
                          if (isSelected) WidgetState.selected,
                        }, size: size),
                        value: isSelected,
                        emphasized: false,
                      )
                    : SpectrumCheckbox(
                        value: isSelected,
                        onChanged: (value) => choose(value ?? false),
                        size: size,
                      ),
              ),
            ),
          ),
      ],
    );
  }

  Widget? _words(SpectrumPart part, double room) {
    final c = part.colors;
    final type = part.type;
    final heading = switch (size) {
      SpectrumSize.xs || SpectrumSize.s => type.title.xs,
      SpectrumSize.m => type.title.s,
      SpectrumSize.l => type.title.m,
      SpectrumSize.xl => type.title.l,
    };
    final about = switch (size) {
      SpectrumSize.xs || SpectrumSize.s => type.ui.xs.copyWith(height: 1.5),
      SpectrumSize.m => type.body.xs,
      SpectrumSize.l => type.body.s,
      SpectrumSize.xl => type.body.m,
    };
    final top = title;
    final end = menu;
    final line = top == null
        ? null
        : DefaultTextStyle(
            style: part.text(heading, part.ink(c.heading)),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            child: top,
          );
    final foot = footer;
    final parts = [
      if (line != null)
        end == null
            ? line
            : Row(
                spacing: 4,
                children: [
                  Expanded(child: line),
                  // It does not make the line higher.
                  SizedBox(
                    height: heading.fontSize! * heading.height!,
                    child: OverflowBox(
                      fit: OverflowBoxFit.deferToChild,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: end,
                    ),
                  ),
                ],
              ),
      if (description case final more?)
        DefaultTextStyle(
          style: about.copyWith(color: c.body),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          child: more,
        ),
      if (child case final own?)
        DefaultTextStyle(
          style: about.copyWith(color: c.body),
          child: own,
        ),
    ];
    if (parts.isEmpty && foot == null) return null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, own) in parts.indexed) ...[
          if (i > 0)
            SizedBox(
              height: switch (size) {
                SpectrumSize.xs || SpectrumSize.s => 4,
                SpectrumSize.xl => 8,
                _ => 6,
              },
            ),
          own,
        ],
        if (foot != null) ...[
          if (parts.isNotEmpty) SizedBox(height: room * 1.5),
          DefaultTextStyle(
            style: about.copyWith(color: c.body),
            // As wide as it is: a button alone doesn't fill the card.
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: foot,
            ),
          ),
        ],
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumSize>('size', size))
      ..add(EnumProperty<SpectrumCardDensity>('density', density))
      ..add(EnumProperty<SpectrumCardVariant>('variant', variant))
      ..add(FlagProperty('isSelected', value: isSelected, ifTrue: 'chosen'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
