part of '../stint_comic.dart';

/// A line of ink, as a panel's: black in light mode, light in dark.
BorderSide _ink(BuildContext context, [double width = 3]) {
  final t = context.comicTheme;
  return BorderSide(color: t.colors.darkModeLine, width: t.borderWidth(width));
}

/// [words] in the lettering, or in the hand where that has no letters for them.
TextStyle _lettered(BuildContext context, String words, double size) {
  final t = context.comicTheme;
  return comicDisplayFor(
    words,
    t.type.letter(size, lineHeight: 1.05),
    locale: Localizations.maybeLocaleOf(context),
  );
}

/// The [i]th ink of the print run, for a part of a bar or a project.
Color _printAt(BuildContext context, int i) {
  final c = context.comicTheme.colors;
  final inks = [
    c.shade,
    c.caption,
    c.drama,
    c.monogramTertiary,
    c.art2,
    c.primary,
    c.art4,
    c.art1,
  ];
  return inks[math.max(0, i) % inks.length];
}

/// Whose colour it is: on their face, behind them, in a bar.
Color _printOf(BuildContext context, String who) =>
    _printAt(context, everybody.indexOf(who));

/// What a field is filled with: paper in light mode, the card in dark.
Color _fieldFill(BuildContext context) {
  final c = context.comicTheme.colors;
  return c.brightness == Brightness.dark ? c.card : c.control;
}

/// Black or paper, whichever reads on [ground].
Color _inkOn(BuildContext context, Color ground) {
  final c = context.comicTheme.colors;
  return ground.computeLuminance() > .22 ? c.onCaption : c.paper;
}

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// A teammate's head. A person's is round, an agent's a star, so that nobody
/// takes one for the other.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    final fill = _printOf(context, who);
    if (sign == null) {
      return ComicPerson(
        initials: initialsOf(context.words.avatarName(name)),
        semanticLabel: name,
        size: size,
        style: ComicStyle(
          backgroundColor: WidgetStatePropertyAll(fill),
          textStyle: WidgetStatePropertyAll(
            TextStyle(color: _inkOn(context, fill)),
          ),
        ),
      );
    }
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: _Star(
          size: size,
          fill: fill,
          child: Icon(sign, size: size * .46, color: _inkOn(context, fill)),
        ),
      ),
    );
  }
}

/// A burst: an agent's head, and small, the mark of what waits for the reader.
class _Star extends StatelessWidget {
  const _Star({required this.size, this.fill, this.child});

  final double size;
  final Color? fill;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, small = size <= 20;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill ?? t.colors.drama,
          shape: StarBorder(
            points: small ? 8 : 12,
            innerRadiusRatio: small ? .66 : .8,
            side: BorderSide(
              color: t.colors.outline,
              width: small ? 1.5 : t.rule(size < 34 ? 1.8 : 2.5),
            ),
          ),
        ),
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}

/// A colour of a bar, as a small inked square beside its name.
class _Swatch extends StatelessWidget {
  const _Swatch(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 12,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        border: Border.fromBorderSide(_ink(context, 1.5)),
      ),
    ),
  );
}

/// A sign on an inked square of its own.
class _Tile extends StatelessWidget {
  const _Tile(this.icon, {this.color, this.size = 36});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.comicTheme.colors, fill = color ?? c.inset;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          border: Border.fromBorderSide(_ink(context, 2)),
          borderRadius: _cornersOf(context, size),
        ),
        child: Icon(
          icon,
          size: size * .52,
          color: color == null ? c.text : _inkOn(context, fill),
        ),
      ),
    );
  }
}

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

/// A project's sign and its ink.
(IconData, Color) _projectOf(BuildContext context, String project) =>
    switch (context.crew.signOf(project)) {
      (:final sign, :final hue)? => (
        _projectSigns[sign],
        _printAt(context, hue),
      ),
      null => () {
        final i = math.max(0, everyProject.indexWhere((p) => p.id == project));
        return (_projectIcons[i], _printAt(context, i));
      }(),
    };

class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _projectOf(context, project);
    return _Tile(icon, color: color, size: small ? 26 : 38);
  }
}

/// A button with a sign for its words, which stand beside it under a pointer. A
/// [bare] one has no box: at a row's end, over a panel's corner.
class _IconAct extends StatelessWidget {
  const _IconAct({
    required this.icon,
    required this.label,
    required this.act,
    this.hint,
    this.bare = false,
    this.main = false,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? act;
  final bool bare, main;
  final (int, String)? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.comicTheme.colors;
    return ComicTooltip(
      message: hint ?? label,
      child: bare
          ? ComicPressable(
              onPressed: act,
              semanticLabel: label,
              child: SizedBox.square(
                dimension: 40,
                child: Icon(icon, size: 20),
              ),
            )
          : ComicIconButton(
              Icon(icon),
              semanticLabel: label,
              // As high as a button, and as a field.
              size: ComicChromeMetrics.field,
              badge: switch (badge) {
                (final count, _) when count > 0 => count,
                _ => null,
              },
              badgeLabel: badge?.$2,
              style: main
                  ? ComicStyle(
                      backgroundColor: WidgetStatePropertyAll(c.primary),
                      foregroundColor: WidgetStatePropertyAll(c.onPrimary),
                    )
                  : null,
              onPressed: act,
            ),
    );
  }
}

/// A way on in a line of words, underlined in their own hand.
class _Link extends StatelessWidget {
  const _Link(this.label, {required this.act});

  final String label;
  final VoidCallback? act;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme;
    return ComicPressable(
      onPressed: act,
      target: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ComicSpace.tight),
        child: Text(
          label,
          style: t.type.meta.copyWith(
            color: act == null ? null : t.colors.text,
            fontWeight: FontWeight.w800,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}

/// How much is new, small enough for the end of a row's line.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.label});

  final int count;

  /// The same in words.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, c = t.colors;
    return Semantics(
      label: label,
      excludeSemantics: label != null,
      child: Container(
        constraints: BoxConstraints(
          minWidth: MediaQuery.textScalerOf(context).scale(22),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: c.drama,
          border: Border.all(color: c.outline, width: t.rule()),
          borderRadius: _cornersOf(context, 22),
        ),
        child: Text(
          context.words.number(count),
          textAlign: TextAlign.center,
          style: t.type.label.copyWith(
            color: _inkOn(context, c.drama),
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}

/// The line between two rows.
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme;
    return SizedBox(
      height: t.rule(),
      child: ColoredBox(color: t.colors.divider),
    );
  }
}

/// A title over a part of a page, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final name = Semantics(
      header: true,
      child: Text(title, style: _lettered(context, title, 24)),
    );
    final end = this.end == null
        ? null
        : DefaultTextStyle.merge(
            style: context.kit.text(context).quiet,
            child: this.end!,
          );
    // Large text sets the end below a title whose words need the row.
    if (largeText(context)) {
      return RawBesideOrUnder(spacing: ComicSpace.near, end: end, child: name);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: ComicSpace.near,
      children: [
        Expanded(child: name),
        ?end,
      ],
    );
  }
}

/// Round parts whose titles stand on the page itself, over their panel or,
/// where what they hold are [panels] already, over those.
class _Loose extends InheritedWidget {
  const _Loose({this.panels = false, required super.child});

  final bool panels;

  static _Loose? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Loose>();

  @override
  bool updateShouldNotify(_Loose oldWidget) => panels != oldWidget.panels;
}

/// A panel, or no more than its [child] on a sheet that is one already.
class _Part extends StatelessWidget {
  const _Part({this.padding, required this.child});

  final EdgeInsets? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      _InPanel.of(context) ? child : ComicPanel(padding: padding, child: child);
}

/// A part of a page under its title.
class _Section extends StatelessWidget {
  const _Section(this.title, {this.end, required this.child});

  final String title;
  final Widget? end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final loose = _Loose.of(context), inPanel = _InPanel.of(context);
    final part = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: loose == null ? ComicSpace.near : ComicSpace.close,
      children: [
        _Heading(title, end: end),
        if (loose == null || loose.panels)
          child
        else
          // Its rows bring room of their own above and under them.
          ComicPanel(
            padding: EdgeInsets.symmetric(
              horizontal: context.isPhone ? ComicSpace.near : ComicSpace.gap,
              vertical: ComicSpace.tight,
            ),
            child: child,
          ),
      ],
    );
    return loose != null
        ? part
        : inPanel
        // A sheet's parts stand further apart than their own lines.
        ? Padding(
            padding: const EdgeInsets.only(top: ComicSpace.close),
            child: part,
          )
        : ComicPanel(child: part);
  }
}

/// Round what stands on one sheet already: its parts draw no panel.
class _InPanel extends InheritedWidget {
  const _InPanel({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InPanel>() != null;

  @override
  bool updateShouldNotify(_InPanel oldWidget) => false;
}

/// A row that presses. Under the pointer its fill runs past the panel's words at
/// either side, and over the rules above and under it.
class _InkRow extends StatelessWidget {
  const _InkRow({
    super.key,
    this.leading,
    this.trailing,
    this.act,
    this.selected = false,
    required this.onPressed,
    required this.child,
  });

  final Widget? leading, trailing;

  /// A key at the row's end, on its fill, with its own press.
  final Widget? act;
  final bool selected;
  final VoidCallback? onPressed;
  final Widget child;

  static const _reach = ComicSpace.near;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, rule = t.rule();
    final Widget line = Padding(
      padding: EdgeInsets.symmetric(horizontal: _reach, vertical: 11 + rule),
      child: Row(
        spacing: ComicSpace.near,
        children: [
          ?leading,
          Expanded(child: child),
          ?trailing,
          if (act != null) const StintRowSpace(),
        ],
      ),
    );
    return StintRow(
      reach: EdgeInsets.symmetric(horizontal: _reach, vertical: rule),
      control: act,
      row: ColoredBox(
        color: selected
            ? t.colors.caption
            : t.colors.caption.withValues(alpha: 0),
        // Nothing to press is no pressed thing screened back.
        child: onPressed == null
            ? MergeSemantics(child: line)
            : ComicPressable(
                onPressed: onPressed,
                selected: selected ? true : null,
                child: selected
                    ? ComicLetteringScope(t.colors.onCaption, child: line)
                    : line,
              ),
      ),
    );
  }
}

/// A print of [color] in dots, ruled at its foot: the ground of a scene.
class _Print extends StatelessWidget {
  const _Print({required this.color, required this.child, this.ruled = true});

  final Color color;
  final Widget child;
  final bool ruled;

  @override
  Widget build(BuildContext context) {
    final paper = context.comicTheme.colors.paper;
    final print = ColoredBox(
      color: Color.lerp(color, paper, .28)!,
      child: ComicBenDay(color: color, child: child),
    );
    return ruled
        ? DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(border: Border(bottom: _ink(context))),
            child: print,
          )
        : print;
  }
}

/// Whose hours went into something, in one inked bar; with a [legend] each part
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
    final t = context.comicTheme, text = context.kit.text(context);
    final sum = parts.fold(0.0, (sum, part) => sum + part.value);
    return RawPartsMeter(
      parts: parts,
      total: left == null ? null : sum + left!.$1,
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      semanticLabel: label,
      builder: (context, details) {
        final all = [...details.parts, ?details.free];
        Color colorOf(int i) =>
            i < parts.length ? parts[i].color! : t.colors.track;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RawPartsMeterBar(
              child: Container(
                height: 24,
                padding: EdgeInsets.all(t.rule()),
                color: t.colors.darkModeLine,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: t.rule(),
                  children: [
                    for (final (i, part) in all.indexed)
                      if (part.share > 0)
                        Expanded(
                          flex: math.max(1, (part.share * 1000).round()),
                          child: ColoredBox(
                            color: colorOf(i),
                            child: details.active == i
                                ? ComicBenDay(
                                    color: _inkOn(context, colorOf(i)),
                                    radius: 1.4,
                                  )
                                : null,
                          ),
                        ),
                  ],
                ),
              ),
            ),
            if (legend)
              for (final (i, part) in all.indexed)
                RawPartsMeterItem(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.only(top: ComicSpace.close),
                    child: Row(
                      spacing: ComicSpace.close,
                      children: [
                        _Swatch(colorOf(i)),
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

/// A few days' minutes as inked columns, how many over each; an empty day is a
/// line. With [onPressed] a day can be picked.
class _DayBars extends StatelessWidget {
  const _DayBars({
    required this.label,
    required this.names,
    required this.minutes,
    required this.lit,
    this.height = 104,
    this.onPressed,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;

  /// The day that is lit.
  final int lit;
  final double height;
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, c = t.colors, w = context.words;
    final most = math.max(1, minutes.reduce(math.max));
    // Where one number or name needs to be smaller, all of them are.
    double widestOf(Iterable<String> texts, TextStyle style) => [
      for (final text in texts)
        widthOfAll(context, [TextSpan(text: text)], style),
    ].reduce(math.max).ceilToDouble();
    Widget fitted(String text, double width, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: width,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          style: style,
        ),
      ),
    );
    final number = t.type.label.copyWith(letterSpacing: 0);
    final today = t.type.small.copyWith(
      color: c.text,
      fontWeight: FontWeight.w800,
    );
    final hours = [for (final day in minutes) day == 0 ? '' : w.hours(day)];
    final hoursWidth = widestOf(hours, number);
    final namesWidth = widestOf(names, today);
    Widget column(int i) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        fitted(hours[i], hoursWidth, number),
        const SizedBox(height: ComicSpace.tight),
        if (minutes[i] == 0)
          SizedBox(
            height: t.borderWidth(3),
            child: ColoredBox(color: c.divider),
          )
        else
          Container(
            height: math.max(8, height * minutes[i] / most),
            decoration: BoxDecoration(
              color: i == lit ? c.caption : c.shade,
              border: Border.fromBorderSide(_ink(context, 2.5)),
            ),
            child: i == lit ? null : ComicBenDay(color: c.dotTint, radius: 1.6),
          ),
        const SizedBox(height: ComicSpace.tight),
        fitted(names[i], namesWidth, i == lit ? today : t.type.small),
      ],
    );
    String said(int i) => '${names[i]} ${w.duration(minutes[i])}';
    final bars = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: ComicSpace.close,
      children: [
        for (var i = 0; i < minutes.length; i++)
          Expanded(
            child: onPressed == null
                ? column(i)
                : ComicPressable(
                    onPressed: () => onPressed!(i),
                    semanticLabel: said(i),
                    selected: i == lit,
                    child: ExcludeSemantics(child: column(i)),
                  ),
          ),
      ],
    );
    return onPressed == null
        ? Semantics(
            image: true,
            excludeSemantics: true,
            label: [
              label,
              for (var i = 0; i < minutes.length; i++) said(i),
            ].join(w.listSeparator),
            child: bars,
          )
        : Semantics(
            container: true,
            explicitChildNodes: true,
            label: label,
            child: bars,
          );
  }
}

/// How far a project is: its steps as cells, those behind it filled.
class _Steps extends StatelessWidget {
  const _Steps(this.names, {required this.now});

  final List<String> names;
  final int now;

  @override
  Widget build(BuildContext context) => ComicStepProgress(
    count: names.length,
    currentStep: now,
    name: Text(names[now]),
  );
}

/// Names and what they are, in two columns.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (name, value, onPressed)) in terms.indexed) ...[
            if (i > 0) const _Rule(),
            () {
              final Widget line = Padding(
                padding: const EdgeInsets.symmetric(vertical: ComicSpace.close),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ComicSpace.near,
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
                        ),
                      ),
                    ),
                  ],
                ),
              );
              return onPressed == null
                  ? MergeSemantics(child: line)
                  : ComicPressable(
                      onPressed: onPressed,
                      semanticLabel: '$name, $value',
                      child: ExcludeSemantics(child: line),
                    );
            }(),
          ],
        ],
      ),
    );
  }
}

/// One of Stint's pages on Comic's scaffold: its bar, and its panels on
/// newsprint. In a wide window it stands in the middle of its room, its bar's
/// words with it.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.note,
    this.back,
    this.acts = const [],
    this.under,
    this.scroll = true,
    this.footer,
    required this.body,
  });

  final String title;

  /// What the page is about, in a caption after its name.
  final String? note;
  final VoidCallback? back;
  final List<Widget> acts;

  /// What stands under the bar while the page scrolls: its views.
  final Widget? under;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  /// The most a page's panels take: what a window of 1440 leaves them beside
  /// the list, and beside a sheet too.
  static double measureOf(BuildContext context) =>
      // A chat on its own is as wide as its talk, its bar's words too.
      switch (PageColumn.widthOf(context)) {
        final column? => column - marginsOf(context).horizontal,
        null =>
          1378 -
              _SideList.widthOf(context) -
              (_HasSide.of(context) ? _Workbench.width : 0),
      };

  static EdgeInsets marginsOf(BuildContext context) => context.comicTheme.desk
      ? const EdgeInsets.fromLTRB(
          ComicSpace.tier,
          ComicSpace.room,
          ComicSpace.tier,
          ComicSpace.spread,
        )
      : EdgeInsets.fromLTRB(
          context.isPhone ? ComicSpace.near : ComicSpace.room,
          context.isPhone ? ComicSpace.near : ComicSpace.wide,
          context.isPhone ? ComicSpace.near : ComicSpace.room,
          ComicSpace.room,
        );

  @override
  Widget build(BuildContext context) {
    final margins = marginsOf(context);
    return RawRoutePresentationScope(
      presentation: back == null
          ? RawRoutePresentation.root
          : RawRoutePresentation.pushed,
      child: LayoutBuilder(
        builder: (context, box) {
          final side = math.max(
            0.0,
            ((box.maxWidth - margins.horizontal - measureOf(context)) / 2)
                .floorToDouble(),
          );
          final inset = margins + EdgeInsets.symmetric(horizontal: side);
          return StandsAtItsEnd(
            child: KeyedSubtree(
              key: context.scrollKey,
              child: ComicScaffold(
                topBar: InsidePage(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ComicAppBar(
                        title: switch (note) {
                          final note? => _Captioned(title, note),
                          null => Text(title),
                        },
                        style: ComicStyle(
                          padding: WidgetStatePropertyAll(
                            EdgeInsets.only(
                              left: inset.left,
                              right: inset.right,
                            ),
                          ),
                        ),
                        leading: back == null
                            ? null
                            : _IconAct(
                                icon: LucideIcons.arrowLeftDir,
                                label: context.words.back,
                                act: back,
                              ),
                        actions: acts,
                      ),
                      if (under case final under?)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            inset.left,
                            ComicSpace.near,
                            inset.right,
                            scroll ? 0 : ComicSpace.near,
                          ),
                          child: under,
                        ),
                    ],
                  ),
                ),
                scroll: scroll,
                fullBleed: true,
                footer: switch (footer) {
                  // It begins and ends where the page over it does.
                  final footer?
                      when !context.isPhone && !context.comicTheme.desk =>
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: inset.left - ComicSpace.near,
                      ),
                      child: footer,
                    ),
                  final footer => footer,
                },
                body: InsidePage(
                  child: Padding(
                    // What scrolls by itself runs to the window's foot.
                    padding: scroll ? inset : inset.copyWith(bottom: 0),
                    child: _Inset(inset, child: body),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A page's name with a caption after it: it stays there whatever can be done at
/// the bar's end.
class _Captioned extends StatelessWidget {
  const _Captioned(this.name, this.caption);

  final String name, caption;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ComicSpace.gap,
      children: [
        Flexible(
          child: Text(
            upperCaseFor(name, locale),
            semanticsLabel: name,
            style: comicDisplayFor(
              name,
              DefaultTextStyle.of(context).style,
              locale: locale,
            ),
          ),
        ),
        Flexible(child: ComicTag(Text(caption))),
      ],
    );
  }
}

/// What a page leaves free round its body, for what runs over that again.
class _Inset extends InheritedWidget {
  const _Inset(this.inset, {required super.child});

  final EdgeInsets inset;

  static EdgeInsets of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Inset>()?.inset ??
      _Page.marginsOf(context);

  @override
  bool updateShouldNotify(_Inset oldWidget) => inset != oldWidget.inset;
}

/// Whether a page has a sheet beside it: its panels are narrower then.
class _HasSide extends InheritedWidget {
  const _HasSide(this.hasSide, {required super.child});

  final bool hasSide;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HasSide>()?.hasSide ?? false;

  @override
  bool updateShouldNotify(_HasSide oldWidget) => hasSide != oldWidget.hasSide;
}

/// A [page], with what belongs to it on a sheet of its own at the window's end.
/// It stays the same page as its [side] comes and goes.
class _Workbench extends StatelessWidget {
  const _Workbench({required this.page, required this.side});

  final Widget page;
  final Widget? side;

  static const width = 344.0;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        // Tab walks a sheet whole before the one beside it.
        child: FocusTraversalGroup(
          policy: StintPaneTraversalPolicy(
            requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                ?.requestFocusCallback,
          ),
          child: _HasSide(side != null, child: page),
        ),
      ),
      if (side case final side?)
        RawToasterKeepClear(
          edge: RawKeepClearEdge.end,
          child: SizedBox(
            width: width,
            child: StintPane.side(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.comicTheme.colors.card,
                  border: BorderDirectional(start: _ink(context)),
                ),
                child: PagePart(
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                    child: _InPanel(child: side),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
