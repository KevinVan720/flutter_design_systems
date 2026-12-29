part of '../stint_minimal.dart';

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

const _projectIcons = [
  LucideIcons.panelsTopLeft,
  LucideIcons.bookOpen,
  LucideIcons.shapes,
  LucideIcons.signpost,
  LucideIcons.printer,
];

/// The signs a new project can have.
const _projectSigns = [
  LucideIcons.leaf,
  LucideIcons.map,
  LucideIcons.camera,
  LucideIcons.palette,
  LucideIcons.bird,
  LucideIcons.trees,
  LucideIcons.megaphone,
  LucideIcons.store,
];

/// The [i]th shade of ink in a bar: a sheet in one ink tells its parts apart by
/// how dark they are.
Color _shadeOf(BuildContext context, int i) {
  final t = context.minimalTheme;
  const strengths = [1.0, .62, .38, .8, .26, .5, .7, .18];
  return Color.lerp(
    t.background,
    t.foreground,
    strengths[math.max(0, i) % strengths.length],
  )!;
}

/// A teammate's picture. People are round with their initials in grey, agents a
/// square of ink with a sign, so that nobody takes one for the other.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: sign == null
            ? MinimalAvatar(context.words.avatarName(name), size: size)
            : SizedBox.square(
                dimension: size,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.foreground,
                    borderRadius: BorderRadius.circular(
                      math.min(size * .3, t.shapeScheme.corners.small),
                    ),
                  ),
                  child: Icon(sign, size: size * .5, color: t.background),
                ),
              ),
      ),
    );
  }
}

/// A project's sign: in a row its line alone, over a page on a tile.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final icon = switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _projectSigns[sign],
      null =>
        _projectIcons[math.max(
          0,
          everyProject.indexWhere((p) => p.id == project),
        )],
    };
    return small
        ? Icon(icon, size: 18, color: context.minimalTheme.mutedForeground)
        : MinimalIconTile(Icon(icon), size: 36);
  }
}

/// A button with a sign for its words, which stand beside it under a pointer.
class _IconAct extends StatelessWidget {
  const _IconAct({
    required this.icon,
    required this.label,
    required this.act,
    this.hint,
    this.small = false,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? act;
  final bool small;

  @override
  Widget build(BuildContext context) => MinimalTooltip(
    message: hint ?? label,
    child: MinimalIconButton(
      Icon(icon),
      semanticLabel: label,
      onPressed: act,
      size: small ? MinimalButtonSize.small : MinimalButtonSize.medium,
      variant: MinimalIconButtonVariant.ghost,
    ),
  );
}

/// The hairline between two things, or the room a theme without hairlines
/// leaves between them.
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return t.dividers.ruled
        ? SizedBox(
            height: t.rule.width,
            child: ColoredBox(color: t.rule.color),
          )
        : SizedBox(height: t.dividers.gap);
  }
}

/// The edge a bar or the list beside the page has in [style], else the theme's
/// rule.
BorderSide _edge(MinimalStyle? style, MinimalThemeData t) =>
    style?.side?.resolve(const {}) ?? t.rule;

/// Rows under each other on hairlines.
class _Ruled extends StatelessWidget {
  const _Ruled(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed) ...[if (i > 0) const _Rule(), row],
    ],
  );
}

/// What belongs together: on the page itself, as Minimal's lists stand; in a
/// card where the theme's cards are raised, so that a page of cards has nothing
/// loose on it.
class _Group extends StatelessWidget {
  const _Group({required this.child, this.space = MinimalSpacing.s4});

  final Widget child;

  /// The room over and under it in its card.
  final double space;

  static bool raised(BuildContext context) =>
      context.minimalTheme.cardTreatment == MinimalCardTreatment.raised;

  @override
  Widget build(BuildContext context) =>
      !raised(context) || MinimalCard.contains(context)
      ? child
      : MinimalCard(
          padding: EdgeInsets.symmetric(
            horizontal: MinimalSpacing.s16,
            vertical: space,
          ),
          child: child,
        );
}

/// Whether the style in force stands every group in a box, its heading in a row
/// of its own at the top.
bool _boxed(BuildContext context) =>
    siteHeadRows(context.crew.c.settings.preset);

/// The button that makes something new, the main one of its page in a style that
/// has one on every page.
MinimalButtonVariant _newAct(BuildContext context) => _boxed(context)
    ? MinimalButtonVariant.primary
    : MinimalButtonVariant.secondary;

/// A group under its heading: over it, or in the head row of its box.
class _Titled extends StatelessWidget {
  const _Titled({
    required this.title,
    this.count,
    this.end,
    this.space = MinimalSpacing.s4,
    required this.child,
  });

  final String title;

  /// How many there are.
  final String? count;

  /// What stands at the end of the heading in place of a [count].
  final Widget? end;

  /// The room over and under [child] in its card.
  final double space;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    if (!_boxed(context) || MinimalCard.contains(context)) {
      return MinimalSection(
        title: title,
        count: end ?? stintText(count),
        child: _Group(space: space, child: child),
      );
    }
    final t = context.minimalTheme;
    return Padding(
      padding: const EdgeInsets.only(top: MinimalSpacing.s16),
      child: _Boxed(
        space: space,
        head: Row(
          spacing: MinimalSpacing.s8,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: t.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            ?end,
            if (count != null) _Pill(count),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// A box with a frame, its [head] on a quiet ground over [child].
class _Boxed extends StatelessWidget {
  const _Boxed({
    required this.head,
    this.space = MinimalSpacing.s4,
    required this.child,
  });

  final Widget head;
  final double space;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final corner = Radius.circular(
      math.max(0, t.shapeScheme.corners.medium - 1),
    );
    return MinimalCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: corner),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.sunken,
                border: Border(bottom: BorderSide(color: t.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MinimalSpacing.s16,
                  vertical: MinimalSpacing.s8,
                ),
                child: head,
              ),
            ),
          ),
          // A card of its own to the rows, so they keep to its inset.
          MinimalCard(
            padding: EdgeInsets.symmetric(
              horizontal: MinimalSpacing.s16,
              vertical: space,
            ),
            style: MinimalStyle(
              side: const WidgetStatePropertyAll(BorderSide.none),
              backgroundColor: WidgetStatePropertyAll(
                t.card.withValues(alpha: 0),
              ),
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// A figure on a pill.
class _Pill extends StatelessWidget {
  const _Pill(this.figure);

  final String figure;

  /// The room at either side of the figure.
  static const inset = 7.0;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: t.shapeScheme.corners.border(RawCorner.full),
        color: t.borderStrong.withValues(alpha: .2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: inset, vertical: 1),
        child: Text(
          figure,
          maxLines: 1,
          style: t.caption.copyWith(
            color: t.foreground,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// A page's own bar on a phone, in the theme of the bar across the window where
/// a style has one.
class _InBar extends StatelessWidget {
  const _InBar({required this.child});

  final Widget child;

  static MinimalThemeData? themeOf(BuildContext context) {
    if (!context.isPhone) return null;
    final prefs = context.crew.c.settings;
    return siteBarTheme(
      context,
      prefs.preset,
      prefs.accent,
      context.minimalTheme,
    );
  }

  @override
  Widget build(BuildContext context) => switch (themeOf(context)) {
    final theme? => MinimalTheme(data: theme, child: child),
    null => child,
  };
}

/// A page's head. Beside the app's own list a page stands on its place, and has a
/// way back only where the page itself gives one.
class _Head extends StatelessWidget {
  const _Head({
    required this.title,
    this.facts,
    this.back,
    this.acts = const [],
  });

  final String title;
  final String? facts;
  final Widget? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final pushed =
        back == null &&
        (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
    return _InBar(
      child: MinimalAppBar(
        title: title,
        subtitle: facts,
        large: false,
        leading: pushed ? const SizedBox.shrink() : back,
        // The bar leaves a gap after what leads it, and after nothing too.
        style: pushed
            ? const MinimalStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsetsDirectional.only(
                    start:
                        MinimalChromeMetrics.gutter -
                        MinimalChromeMetrics.barCrumbGap,
                    end: MinimalChromeMetrics.gutter,
                  ),
                ),
              )
            : null,
        actions: acts,
      ),
    );
  }
}

/// Whose hours went into something, in one bar of ink; with a [legend] each part
/// is named under it.
class _HoursBar extends StatelessWidget {
  const _HoursBar({
    required this.label,
    required this.say,
    required this.parts,
    required this.left,
    required this.legend,
  });

  final String label;
  final String Function(int minutes) say;
  final List<RawMeterPart> parts;
  final (int, String)? left;
  final bool legend;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, text = context.kit.text(context);
    final sum = parts.fold(0.0, (sum, part) => sum + part.value);
    return RawPartsMeter(
      parts: parts,
      total: left == null ? null : sum + left!.$1,
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      semanticLabel: label,
      builder: (context, details) {
        final all = [...details.parts, ?details.free];
        Color colorOf(int i) => i < parts.length ? parts[i].color! : t.border;
        final active = details.active;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RawPartsMeterBar(
              child: Padding(
                // More to point at than the bar itself.
                padding: const EdgeInsets.symmetric(
                  vertical: MinimalSpacing.s8,
                ),
                child: SizedBox(
                  height: 6,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 1,
                    children: [
                      for (final (i, part) in all.indexed)
                        if (part.share > 0)
                          Expanded(
                            flex: math.max(1, (part.share * 1000).round()),
                            child: AnimatedOpacity(
                              opacity: active == null || active == i ? 1 : .3,
                              duration: t.motion.fast,
                              child: ColoredBox(color: colorOf(i)),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
            if (legend)
              for (final (i, part) in all.indexed)
                RawPartsMeterItem(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: MinimalSpacing.s4,
                    ),
                    child: Row(
                      spacing: MinimalSpacing.s8,
                      children: [
                        SizedBox.square(
                          dimension: 8,
                          child: ColoredBox(color: colorOf(i)),
                        ),
                        Expanded(child: Text(part.label, style: text.reading)),
                        Text(part.valueText, style: text.small),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

/// Names and what they are, in two columns.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return LayoutBuilder(
      builder: (context, box) => _Ruled([
        for (final (name, value, onPressed) in terms)
          () {
            final Widget line = Padding(
              padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: MinimalSpacing.s12,
                children: [
                  SizedBox(
                    width: box.maxWidth * .4,
                    child: Text(name, style: text.quiet),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      style: text.row.copyWith(
                        decoration: onPressed == null
                            ? null
                            : TextDecoration.underline,
                        decorationColor: text.faint,
                      ),
                    ),
                  ),
                ],
              ),
            );
            return onPressed == null
                ? MergeSemantics(child: line)
                : MinimalPressable(
                    onPressed: onPressed,
                    semanticLabel: '$name, $value',
                    child: ExcludeSemantics(child: line),
                  );
          }(),
      ]),
    );
  }
}

/// A field that starts with [value].
class _StartsWith extends StatefulWidget {
  const _StartsWith(this.value, {required this.builder});

  final String value;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<_StartsWith> createState() => _StartsWithState();
}

class _StartsWithState extends State<_StartsWith> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, controller);
}

/// A talk over its field, with a hairline between them. It runs over the page's
/// margins, but for its end where something stands [beside] it.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({
    required this.talk,
    required this.field,
    this.beside = false,
  });

  final Widget talk, field;
  final bool beside;

  @override
  Widget build(BuildContext context) {
    const over = -MinimalChromeMetrics.gutter;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: over,
          end: beside ? 0 : over,
          top: -_Page.above,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: talk),
              if (beside)
                const _Rule()
              else
                OverflowBox(
                  fit: OverflowBoxFit.deferToChild,
                  minWidth: _PageRoom.of(context),
                  maxWidth: _PageRoom.of(context),
                  child: const _Rule(),
                ),
              Padding(
                padding: MinimalInsets.gutter.copyWith(
                  top: MinimalSpacing.s12,
                  bottom:
                      MinimalSpacing.s12 + MediaQuery.paddingOf(context).bottom,
                ),
                child: field,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One of Stint's pages on Minimal's scaffold. In a wide window it stands in the
/// middle of its room, its bar's words and its foot with it; one that isn't
/// [whole] keeps its lines to a width that is easy to read.
class _Page extends StatelessWidget {
  const _Page({
    this.topBar,
    this.scroll = true,
    this.whole = false,
    this.footer,
    required this.body,
  });

  final Widget? topBar;
  final bool scroll, whole;
  final Widget? footer;
  final Widget body;

  /// The most a page that isn't whole takes, its margins included.
  static const measure = 1216.0;

  /// The room over a page's first line.
  static const above = MinimalSpacing.s16;

  @override
  Widget build(BuildContext context) {
    // A chat on its own is as wide as its talk, its bar's words too.
    final column = PageColumn.widthOf(context);
    return WidePage(
      builder: (context, beside, width) => StandsAtItsEnd(
        child: KeyedSubtree(
          key: context.scrollKey,
          child: _UnderStatus(
            child: MinimalScaffold(
              topBar: switch (topBar) {
                final bar? => InsidePage(child: bar),
                null => null,
              },
              scroll: scroll,
              maxWidth: whole
                  // Never null: the bar would be laid out in another way, and its
                  // tabs be made anew.
                  ? column ?? width
                  : math.min(column ?? measure, width),
              padding: MinimalInsets.gutter.copyWith(
                top: above,
                bottom: MinimalSpacing.s32,
              ),
              footer: footer,
              body: InsidePage(
                child: scroll
                    ? body
                    : _PageRoom(
                        width: width + beside.horizontal,
                        child: Padding(
                          padding: MinimalInsets.gutter.copyWith(top: above),
                          child: body,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A phone's page under the clock and the battery: their ground is the page's,
/// or that of its bar where a style prints the bar in another colour.
class _UnderStatus extends StatelessWidget {
  const _UnderStatus({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bar =
        _InBar.themeOf(context)?.background ??
        context.minimalTheme.components.appBar?.backgroundColor?.resolve(
          const {},
        );
    final top = MediaQuery.paddingOf(context).top;
    if (bar == null || !context.isPhone || top == 0) return child;
    return Stack(
      children: [
        Positioned.fill(
          top: top,
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
        // A pixel over the bar's edge, which may fall between two of the screen's.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: top + 1,
          child: IgnorePointer(
            child: StintUnderSigns(
              ground: bar,
              child: ColoredBox(color: bar),
            ),
          ),
        ),
      ],
    );
  }
}

/// How wide the page round a talk is, for the rule over its field, which runs
/// across it as the rules under its bar do.
class _PageRoom extends InheritedWidget {
  const _PageRoom({required this.width, required super.child});

  final double width;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageRoom>()?.width;

  @override
  bool updateShouldNotify(_PageRoom old) => width != old.width;
}

/// What a style has to say that something is late or wrong.
extension _Reds on MinimalThemeData {
  /// Whether it has a colour for it. Without one, weight and form say it.
  bool get hasRed => destructiveText != foreground;
}

/// Durations on one line of Geist Mono. The face draws every space as wide as
/// a digit, and Minimal narrows only the one a line may break at; so that one
/// stands between a number and its unit, and the wide one after the unit.
extension _MonoDurations on StintWords {
  static const _wide = '\u{a0}';

  String monoDuration(int minutes) {
    final text = duration(minutes);
    if (!text.contains(_wide)) return text;
    return text.replaceAllMapped(
      RegExp('[ $_wide]'),
      (space) => space[0] == ' ' ? _wide : ' ',
    );
  }
}
