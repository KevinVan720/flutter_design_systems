import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawLinearGradient, RawWidgetsLocalizations, avatarGroupStep;

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../localizations.dart';
import '../../parts/cap.dart';
import '../../parts/cut.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';

/// The size of a [FrostedAvatar] and of its letters.
enum FrostedAvatarSize {
  /// For a top bar: 40 wide.
  regular(FrostedChromeMetrics.avatar, FrostedChromeMetrics.avatarType),

  /// For a row, and at the bottom of the sidebar: 36 wide.
  small(FrostedChromeMetrics.avatarSmall, FrostedChromeMetrics.avatarTypeSmall),

  /// For a row of people: 52 wide.
  large(FrostedChromeMetrics.avatarLarge, FrostedChromeMetrics.avatarTypeLarge),

  /// For a profile: 80 wide.
  extraLarge(
    FrostedChromeMetrics.avatarProfile,
    FrostedChromeMetrics.avatarTypeProfile,
  );

  const FrostedAvatarSize(this.diameter, this.fontSize);

  /// The width of the avatar.
  final double diameter;

  /// The size of the letters.
  final double fontSize;
}

/// The [initials] of a person on a round background in pale colours, or an
/// [image]. The initials show until the image is loaded, or when it can't be.
///
/// With [onPressed] it is a link with [name]. In a row of people [selected]
/// adds a ring, and [dimmed] makes the others pale.
///
/// ```dart
/// FrostedAvatar('MH', name: 'Profile and settings', onPressed: () => Navigator.of(context).pushNamed('/profile'))
/// ```
class FrostedAvatar extends StatelessWidget {
  /// An avatar with [initials].
  const FrostedAvatar(
    this.initials, {
    this.image,
    this.size = FrostedAvatarSize.regular,
    this.name,
    this.onPressed,
    this.selected = false,
    this.dimmed = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// One or two letters.
  final String initials;

  /// A picture over the initials.
  final ImageProvider? image;

  /// Its size.
  final FrostedAvatarSize size;

  /// What a screen reader reads; null reads the initials.
  final String? name;

  /// Called when it is pressed; null for no action.
  final VoidCallback? onPressed;

  /// {@template frosted.focusNode}
  /// The focus node; null uses its own.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template frosted.autofocus}
  /// Whether it gets the focus when it first appears.
  /// {@endtemplate}
  final bool autofocus;

  /// Whether it is selected, which adds a ring.
  final bool selected;

  /// Whether it is pale, as a person who isn't selected.
  final bool dimmed;

  /// Its style, over [FrostedComponentThemes.avatar], also in the state
  /// `selected`.
  ///
  /// ```dart
  /// FrostedAvatar(
  ///   'MS',
  ///   style: const FrostedStyle(
  ///     shape: WidgetStatePropertyAll(
  ///       RoundedRectangleBorder(
  ///         borderRadius: BorderRadius.all(Radius.circular(10)),
  ///       ),
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor`, `padding` and `iconSize`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final d = size.diameter;
    final s = FrostedStyleLayers(style, t.components.avatar, {
      if (selected) WidgetState.selected,
    }, t);
    final cut = s.given(FrostedCorners.full, alwaysRound: true);
    final fill = s.fill;
    final (edge, edges) = s.edgeOf(t.glass.edge, FrostedStrokes.regular);
    // Not chosen ([dimmed]), the disc stands at the quieter share, washed
    // toward the page (a photo faded), its initials in the quiet ink.
    const share = FrostedChromeMetrics.personDimOpacity;
    Color quiet(Color c) =>
        dimmed ? Color.lerp(t.colorScheme.background, c, share)! : c;
    final pearl = t.pearl.avatarGradient;
    final gradient = dimmed
        ? RawLinearGradient(
            begin: pearl.begin,
            end: pearl.end,
            colors: [for (final c in pearl.colors) quiet(c)],
            stops: pearl.stops,
            tileMode: pearl.tileMode,
            transform: pearl.transform,
          )
        : pearl;
    final initialsInk = dimmed ? t.colorScheme.textSecondary : t.pearl.text;
    final box = s.sizeConstraints?.constrain(Size.square(d)) ?? Size.square(d);
    Widget disc = SizedBox.fromSize(
      size: box,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(
          FrostedStyleLayers.radiusOf(
            cut,
            box.shortestSide,
            box.shortestSide / 2,
          ),
        ),
        shape: cut,
        color: fill == null ? null : quiet(fill),
        gradients: fill == null ? [gradient] : const <Gradient>[],
        edge: edge == null || !dimmed
            ? edge
            : edge.withValues(alpha: edge.a * share),
        edges: edges,
        sheen: t.glass.rim,
        shadows: s.lift(
          (selected
              ? [
                  BoxShadow(
                    color: t.colorScheme.ringInner,
                    spreadRadius: FrostedChromeMetrics.personRingInner,
                  ),
                  BoxShadow(
                    color: t.colorScheme.ringOuter,
                    spreadRadius: FrostedChromeMetrics.personRingOuter,
                  ),
                ]
              : const <BoxShadow>[]),
        ),
        clipChild: image != null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: frostedCapCentred(
                Text(
                  initials,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: s.resolveTextStyle(
                    t.textTheme.monogram
                        .at(size.fontSize)
                        .c(initialsInk)
                        .copyWith(height: 1),
                  ),
                ),
              ),
            ),
            if (image case final image?)
              Opacity(
                opacity: dimmed ? share : 1,
                child: Image(
                  image: image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
          ],
        ),
      ),
    );
    if (onPressed == null) {
      return Semantics(
        label: name ?? initials,
        image: true,
        child: ExcludeSemantics(child: disc),
      );
    }
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: name ?? initials,
      role: FrostedPressRole.link,
      radius: FrostedStyleLayers.radiusOf(cut, d, d / 2),
      shape: cut,
      child: disc,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(
        EnumProperty<FrostedAvatarSize>(
          'size',
          size,
          defaultValue: FrostedAvatarSize.regular,
        ),
      )
      ..add(StringProperty('name', name, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('dimmed', value: dimmed, ifTrue: 'dimmed'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// A number on a [FrostedProfileHero] with its [label], as "5 Accounts".
@immutable
class FrostedProfileCount {
  /// A [count] with a [label].
  const FrostedProfileCount(this.count, this.label);

  /// The number.
  final int count;

  /// What is counted, in the right plural.
  final String label;
}

/// The top of a profile: the avatar, the [name], a [meta] line, the lines of
/// [contact], and up to three [counts], all in the middle.
///
/// ```dart
/// FrostedProfileHero(initials: 'MH', name: Text('Maren Holt'), meta: Text('Member since October 2023'), contact: const ['maren.holt@example.com', '+1 (415) 555-0142'], counts: const [FrostedProfileCount(5, 'Accounts'), FrostedProfileCount(2, 'Cards'), FrostedProfileCount(3, 'Goals')])
/// ```
class FrostedProfileHero extends StatelessWidget {
  /// The top of a profile, with a [name].
  const FrostedProfileHero({
    required this.initials,
    required this.name,
    this.meta,
    this.contact = const <String>[],
    this.counts = const <FrostedProfileCount>[],
    this.style,
    super.key,
  });

  /// One or two letters for the avatar.
  final String initials;

  /// The name.
  final Widget name;

  /// The text below the name.
  final Widget? meta;

  /// How to reach the person, as an email address and a phone number. They are
  /// always written from left to right.
  final List<String> contact;

  /// The numbers at the bottom, side by side.
  final List<FrostedProfileCount> counts;

  /// Its style, over [FrostedComponentThemes.header], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.header],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: FrostedAvatar(initials, size: FrostedAvatarSize.extraLarge),
        ),
        // `.me-hero .avatar--xl { margin-bottom: 8px }` and the hero's
        // gap 6.
        const SizedBox(
          height:
              FrostedChromeMetrics.profileAvatarGap +
              FrostedChromeMetrics.profileGap,
        ),
        Semantics(
          header: true,
          child: frostedText(
            context,
            name,
            t.textTheme.headlineLarge.line(31).tracked(-0.025),
            textAlign: TextAlign.center,
          ),
        ),
        if (meta case final line?) ...[
          const SizedBox(height: FrostedChromeMetrics.profileGap),
          frostedText(
            context,
            line,
            t.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
        if (contact.isNotEmpty) ...[
          const SizedBox(height: FrostedChromeMetrics.profileGap),
          // Addresses and numbers read left to right in any language: under
          // a right-to-left page "+1 (415) 555-0142" showed as
          // "555-0142 (415) 1+".
          Text(
            contact.join('\n'),
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: t.textTheme.bodyMedium.c(t.colorScheme.textTertiary),
          ),
        ],
        if (counts.isNotEmpty) ...[
          const SizedBox(height: FrostedChromeMetrics.profileFactsGap),
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.colorScheme.border)),
            ),
            padding: const EdgeInsets.only(
              top: FrostedChromeMetrics.profileFactsGap,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in counts)
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        spacing: FrostedChromeMetrics.keyValueLineGap,
                        children: [
                          Text(
                            RawWidgetsLocalizations.of(context)
                                .formatDecimal(c.count),
                            style: t.textTheme.stat,
                          ),
                          Text(
                            c.label,
                            textAlign: TextAlign.center,
                            style: t.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
    return Semantics(
      container: true,
      label: frostedPlainText(name),
      explicitChildNodes: true,
      child: Padding(
        padding: const EdgeInsets.only(top: FrostedChromeMetrics.profileTop),
        child: SizedBox(width: double.infinity, child: words),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('initials', initials))
      ..add(DiagnosticsProperty<Widget>('name', name))
      ..add(DiagnosticsProperty<Widget>('meta', meta, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'contact',
          contact,
          defaultValue: const <String>[],
        ),
      )
      ..add(
        IterableProperty<FrostedProfileCount>(
          'counts',
          counts,
          defaultValue: const <FrostedProfileCount>[],
        ),
      );
  }
}

/// Avatars that overlap, for a group of people. After [max] of them a last
/// circle says how many more there are, as "+4".
///
/// With [total] you say how many people there are when you give only some
/// names. A screen reader reads the names shown and how many more there are.
///
/// ```dart
/// FrostedAvatarGroup(const ['Maren Holt', 'Jonas Reyes', 'Ines Park'], total: 7)
/// ```
class FrostedAvatarGroup extends StatelessWidget {
  /// Avatars for [names].
  const FrostedAvatarGroup(
    this.names, {
    this.size = FrostedChromeMetrics.avatarStack,
    this.max = 4,
    this.total,
    this.style,
    super.key,
  }) : assert(max > 0, 'A group shows at least one avatar.');

  /// The names.
  final List<String> names;

  /// The width of an avatar, with its gap.
  final double size;

  /// How many are shown at most.
  final int max;

  /// How many people there are in all, when [names] has only some.
  final int? total;

  /// Its style, over [FrostedComponentThemes.avatarGroup], for the surface
  /// round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.avatarGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final shown = names.take(max).toList();
    final more = (total ?? names.length) - shown.length;
    final count = shown.length + (more > 0 ? 1 : 0);
    final inner = size - FrostedChromeMetrics.avatarStackRing * 2;
    const gap = FrostedChromeMetrics.avatarStackRing;
    final letters = t.textTheme.monogram.at(inner * 0.36).copyWith(height: 1);
    // The likeliest overlap, less where the next round's cut would reach a
    // letter.
    final step = avatarGroupStep(
      context,
      step: size * (1 - FrostedChromeMetrics.avatarStackOverlap),
      size: inner,
      ring: gap,
      initials: [
        for (final (i, name) in shown.indexed)
          if (i < count - 1)
            (
              FrostedFormat.initials(
                name,
                locale: Localizations.maybeLocaleOf(context),
              ),
              letters,
            ),
      ],
    );
    // The next round's centre, along the reading direction.
    final next = Directionality.of(context) == TextDirection.rtl ? -step : step;
    // Each round but the top one is cut clear of the next, grown by the gap.
    Widget ringed(Widget child, {required bool top}) => Padding(
      padding: const EdgeInsets.all(gap),
      child: top
          ? child
          : FrostedCut(
              clipper: FrostedCutClipper(
                (size) =>
                    Path()..addOval((Offset(next, 0) & size).inflate(gap)),
                (next, gap),
              ),
              child: child,
            ),
    );
    return Semantics(
      image: true,
      label: more > 0
          ? FrostedLocalizations.of(context)
                .namesAndMore(shown.join(', '), more)
          : shown.join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: size,
          width: count == 0 ? 0 : size + (count - 1) * step,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (i, name) in shown.indexed)
                PositionedDirectional(
                  start: i * step,
                  child: ringed(
                    top: i == shown.length - 1 && more <= 0,
                    SizedBox.square(
                      dimension: inner,
                      child: FrostedGlass(
                        material: FrostedMaterial.paint,
                        radius: BorderRadius.circular(inner / 2),
                        gradients: [t.pearl.avatarGradient],
                        edge: t.glass.edge,
                        child: Center(
                          child: frostedCapCentred(
                            Text(
                              FrostedFormat.initials(
                                name,
                                locale: Localizations.maybeLocaleOf(context),
                              ),
                              maxLines: 1,
                              textScaler: TextScaler.noScaling,
                              style: letters.c(t.pearl.text),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (more > 0)
                PositionedDirectional(
                  start: shown.length * step,
                  child: ringed(
                    top: true,
                    SizedBox.square(
                      dimension: inner,
                      child: FrostedGlass(
                        material: FrostedMaterial.paint,
                        radius: BorderRadius.circular(inner / 2),
                        color: t.glass.tint,
                        edge: t.glass.edge,
                        child: Center(
                          child: Text(
                            '+${RawWidgetsLocalizations.of(context).formatDecimal(more)}',
                            maxLines: 1,
                            // "+5" in any language, never "5+".
                            textDirection: TextDirection.ltr,
                            textScaler: TextScaler.noScaling,
                            style: t.textTheme.monoSmall
                                .at(inner * 0.34)
                                .copyWith(height: 1),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<String>('names', names))
      ..add(
        DoubleProperty(
          'size',
          size,
          defaultValue: FrostedChromeMetrics.avatarStack,
        ),
      )
      ..add(IntProperty('max', max, defaultValue: 4))
      ..add(IntProperty('total', total, defaultValue: null));
  }
}
