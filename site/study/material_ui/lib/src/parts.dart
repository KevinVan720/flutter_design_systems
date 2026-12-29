part of '../stint_material.dart';

const _agentSigns = <String, IconData>{
  'quill': Icons.draw_outlined,
  'tally': Icons.bar_chart,
  'pin': Icons.push_pin_outlined,
};

const _projectIcons = [
  Icons.space_dashboard_outlined,
  Icons.menu_book_outlined,
  Icons.category_outlined,
  Icons.signpost_outlined,
  Icons.print_outlined,
];

/// The signs a new project can have.
const _projectSigns = [
  Icons.eco_outlined,
  Icons.map_outlined,
  Icons.photo_camera_outlined,
  Icons.palette_outlined,
  Icons.flutter_dash,
  Icons.park_outlined,
  Icons.campaign_outlined,
  Icons.storefront_outlined,
];

/// An icon on a round tile, in one of the seed's containers.
class _Tile extends StatelessWidget {
  const _Tile(this.icon, {this.tone, this.size = 36});

  final IconData icon;
  final (Color, Color)? tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (ground, ink) =
        tone ??
        (
          context.colors.surfaceContainerHighest,
          context.colors.onSurfaceVariant,
        );
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ground,
          borderRadius: BorderRadius.circular(size * .3),
        ),
        child: Icon(icon, size: size * .5, color: ink),
      ),
    );
  }
}

/// A teammate's picture: a person is round, with initials in a quiet tone; an
/// agent is a square of the primary colour with a sign, so that nobody takes
/// one for the other.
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
    final colors = context.colors;
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: sign == null
            ? CircleAvatar(
                radius: size / 2,
                backgroundColor: _toneOf(context, everybody.indexOf(who)).$1,
                foregroundColor: _toneOf(context, everybody.indexOf(who)).$2,
                child: Text(
                  initialsOf(context.words.avatarName(name)),
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: size * .36,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            : _Tile(sign, size: size, tone: (colors.primary, colors.onPrimary)),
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
    final at = math.max(0, everyProject.indexWhere((p) => p.id == project));
    final icon = switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _projectSigns[sign],
      null => _projectIcons[at],
    };
    return small
        // As wide as a small face, so that lists of both share their edges.
        ? SizedBox.square(
            dimension: 24,
            child: Icon(icon, size: 20, color: context.colors.onSurfaceVariant),
          )
        : _Tile(icon, tone: _toneOf(context, at));
  }
}

/// What goes on: at work, a question, done.
class _State extends StatelessWidget {
  const _State(this.state, {required this.size, this.label});

  final RawWorkState state;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget icon(IconData icon, Color color) =>
        Icon(icon, size: size, color: color);
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: switch (state) {
          RawWorkState.working => SizedBox.square(
            dimension: size,
            child: Padding(
              padding: EdgeInsets.all(size * .12),
              child: CircularProgressIndicator(
                value: context.still ? .3 : null,
                strokeWidth: size * .12,
                backgroundColor: colors.secondaryContainer,
              ),
            ),
          ),
          RawWorkState.needsYou => icon(Icons.help, colors.primary),
          RawWorkState.done => icon(Icons.check_circle, colors.primary),
          RawWorkState.paused => icon(
            Icons.pause_circle_outline,
            colors.onSurfaceVariant,
          ),
          RawWorkState.failed => icon(Icons.error, colors.error),
          _ => icon(Icons.schedule, colors.onSurfaceVariant),
        },
      ),
    );
  }
}

/// A title over a part of a page.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.trailing, this.small = false});

  final String title;
  final Widget? trailing;
  final bool small;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    spacing: 8,
    children: [
      Flexible(
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: small
                ? context.type.titleSmall?.copyWith(
                    color: context.colors.primary,
                  )
                : context.type.titleLarge,
          ),
        ),
      ),
      ?trailing,
    ],
  );
}

/// A button with a sign for its words.
class _SignAct extends StatelessWidget {
  const _SignAct(
    this.sign,
    this.label,
    this.onPressed, {
    this.hint,
    this.small = false,
    this.badge,
  });

  final StudioSign sign;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;
  final bool small;
  final (int, String)? badge;

  /// Whether it begins something: on a phone that floats over the page.
  bool get begins => sign == StudioSign.add || sign == StudioSign.write;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(_signs[sign]);
    // Heard as one thing: its whole name and what a press does.
    return MergeSemantics(
      child: Semantics(
        label: hint == null ? null : label,
        child: IconButton(
          tooltip: hint ?? label,
          visualDensity: small ? VisualDensity.compact : null,
          iconSize: small ? 20 : null,
          onPressed: onPressed,
          icon: switch (badge) {
            (final count, final said) when count > 0 => Badge(
              label: Text(context.words.number(count), semanticsLabel: said),
              child: icon,
            ),
            _ => icon,
          },
        ),
      ),
    );
  }
}

/// A line of a menu.
class _MenuLine extends StatelessWidget {
  const _MenuLine(this.choice);

  final StudioChoice<Object?> choice;

  @override
  Widget build(BuildContext context) {
    final ink = choice.danger ? context.colors.error : null;
    return Semantics(
      checked: choice.chosen ? true : null,
      child: IconTheme.merge(
        data: IconThemeData(
          size: 20,
          color: ink ?? context.colors.onSurfaceVariant,
        ),
        child: Row(
          spacing: 12,
          children: [
            // The words say it.
            if (choice.leading case final leading?)
              ExcludeSemantics(child: leading),
            Expanded(
              child: Text(choice.label, style: TextStyle(color: ink)),
            ),
            if (choice.chosen) const Icon(Icons.check),
          ],
        ),
      ),
    );
  }
}

/// The views of a page as Material's tabs.
class _Tabs extends StatefulWidget {
  const _Tabs(this.views, {required this.wide});

  final StudioViews views;
  final bool wide;

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> with TickerProviderStateMixin {
  late TabController tabs = _controller();

  TabController _controller() => TabController(
    length: widget.views.names.length,
    initialIndex: widget.views.open,
    vsync: this,
  );

  @override
  void didUpdateWidget(_Tabs old) {
    super.didUpdateWidget(old);
    if (old.views.names.length != widget.views.names.length) {
      tabs.dispose();
      tabs = _controller();
    } else if (tabs.index != widget.views.open) {
      context.still
          ? tabs.index = widget.views.open
          : tabs.animateTo(widget.views.open);
    }
  }

  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final views = widget.views, style = context.type.titleSmall!;
    final quiet = context.colors.onSurfaceVariant;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: views.label,
      child: LayoutBuilder(
        builder: (context, box) {
          TextSpan name(int i, {required bool counted}) => TextSpan(
            text: views.names[i],
            children: [
              if (counted)
                TextSpan(
                  text: '\u{a0}${views.counts![i]}',
                  style: TextStyle(color: quiet),
                ),
            ],
          );
          final fill = widget.wide, count = views.names.length;
          final badge = MediaQuery.textScalerOf(context).scale(16) + 14;
          double widthOf(int i, {required bool counted}) =>
              widthOfAll(context, [name(i, counted: counted)], style) +
              (views.badges.containsKey(i) ? badge : 0);
          // Filled, every tab is as wide as the others.
          bool fits({required bool counted}) =>
              [for (var i = 0; i < count; i++) widthOf(i, counted: counted)]
                  .every((width) => width + 17 <= box.maxWidth / count);
          // Too many for the line, they are pulled along it.
          final pulled = !fill || !fits(counted: false);
          final counted =
              views.counts != null && (pulled || fits(counted: true));
          return TabBar(
            controller: tabs,
            isScrollable: pulled,
            tabAlignment: pulled ? TabAlignment.start : TabAlignment.fill,
            dividerHeight: fill ? null : 0,
            labelPadding: fill
                ? const EdgeInsets.symmetric(horizontal: 8)
                : null,
            // A press moves to the page, which moves the mark.
            onTap: (i) {
              if (i != views.open) views.onChanged(i);
            },
            tabs: [
              for (final (i, _) in views.names.indexed)
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Text.rich(
                        name(i, counted: counted),
                        maxLines: 1,
                        softWrap: false,
                      ),
                      if (views.badges[i] case (final count, final said))
                        Badge(
                          label: Text(
                            context.words.number(count),
                            semanticsLabel: said,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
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
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (name, value, onPressed) in terms)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    SizedBox(
                      width: box.maxWidth * .4,
                      child: Text(name, style: text.quiet),
                    ),
                    Expanded(
                      child: onPressed == null
                          ? Text(value, style: text.reading)
                          : InkWell(
                              onTap: onPressed,
                              child: Text(
                                value,
                                style: text.reading.copyWith(
                                  color: context.colors.primary,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A text field that starts with [value], or is the page's own [controller]'s.
class _Write extends StatefulWidget {
  const _Write({
    required this.label,
    required this.hint,
    required this.error,
    required this.unit,
    required this.controller,
    required this.value,
    required this.lines,
    required this.most,
    required this.wraps,
    required this.autofocus,
    required this.onChanged,
  });

  final String label;
  final String? hint, error, unit, value;
  final TextEditingController? controller;
  final int lines;
  final int? most;
  final bool wraps, autofocus;
  final ValueChanged<String> onChanged;

  @override
  State<_Write> createState() => _WriteState();
}

class _WriteState extends State<_Write> {
  TextEditingController? own;

  @override
  void dispose() {
    own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller:
        widget.controller ??
        (own ??= TextEditingController(text: widget.value)),
    autofocus: widget.autofocus,
    minLines: widget.wraps ? 1 : widget.lines,
    maxLines: widget.wraps ? 3 : widget.most ?? widget.lines,
    textInputAction: widget.wraps ? TextInputAction.done : null,
    keyboardType: widget.unit == null ? null : TextInputType.number,
    inputFormatters: widget.wraps
        ? [FilteringTextInputFormatter.singleLineFormatter]
        : null,
    onChanged: widget.onChanged,
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      errorText: widget.error,
      suffixText: widget.unit,
      alignLabelWithHint: widget.lines > 1,
    ),
  );
}

/// [child] under a label, with what is said beside it and what is wrong with it.
class _Labelled extends StatelessWidget {
  const _Labelled(this.label, this.child, {this.aside, this.error});

  final String label;
  final Widget child;
  final String? aside, error;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: label, semanticsLabel: ''),
              if (aside != null)
                TextSpan(
                  text: '\u{2002}$aside',
                  style: context.kit.text(context).quiet,
                ),
            ],
          ),
          style: context.type.titleSmall,
        ),
        child,
        if (error case final error?)
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: context.type.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
      ],
    ),
  );
}

/// A field that opens one of Material's own pickers.
class _Opens extends StatelessWidget {
  const _Opens({
    required this.label,
    required this.value,
    this.hint,
    this.error,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String? value, hint, error;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: _Told(
      label: label,
      value: value ?? hint,
      hint: error,
      radius: 4,
      onTap: onPressed,
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          errorText: error,
          suffixIcon: Icon(icon),
        ),
        child: value == null
            ? null
            : Text(value!, style: context.type.bodyLarge),
      ),
    ),
  );
}

/// A field one chooses its value for from a menu as wide as itself.
class _Choice<T extends Object> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.hint,
    required this.error,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String? hint, error;
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => MenuAnchor(
      crossAxisUnconstrained: false,
      style: MenuStyle(
        minimumSize: WidgetStatePropertyAll(Size(box.maxWidth, 0)),
        maximumSize: WidgetStatePropertyAll(Size(box.maxWidth, 360)),
      ),
      menuChildren: [
        for (final (value, name) in options)
          Semantics(
            checked: value == this.value ? true : null,
            child: MenuItemButton(
              autofocus: value == this.value,
              trailingIcon: value == this.value
                  ? const Icon(Icons.check)
                  : null,
              onPressed: () => onChanged(value),
              child: Text(name),
            ),
          ),
      ],
      builder: (context, menu, _) => _Opens(
        label: label,
        value: options.where((o) => o.$1 == value).firstOrNull?.$2,
        hint: hint,
        error: error,
        icon: Icons.arrow_drop_down,
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    ),
  );
}

/// A talk over its field. It runs over the page's margins, but for its end
/// where something stands [beside] it.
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
    final over = -_Page.marginOf(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: over,
          end: beside ? 0 : over,
          top: -8,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: talk),
              _Foot(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    -over,
                    4,
                    -over,
                    (context.isPhone ? 8 : 20) +
                        MediaQuery.paddingOf(context).bottom,
                  ),
                  child: field,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What stands at the foot of a page and stays free of a snack bar.
class _Foot extends StatelessWidget {
  const _Foot({required this.child});

  final Widget child;

  /// How high the feet reach on the page that is open.
  static double reachOf(BuildContext context) {
    var reach = 0.0;
    void visit(Element element) {
      if (element.widget is _Foot) {
        reach = math.max(reach, element.size?.height ?? 0);
      } else {
        element.visitChildElements(visit);
      }
    }

    ModalRoute.of(context)?.subtreeContext?.visitChildElements(visit);
    return reach;
  }

  @override
  Widget build(BuildContext context) => child;
}

/// The talk, which follows its end, and the way to it when it is out of sight.
class _FollowEnd extends StatelessWidget {
  const _FollowEnd({
    required this.controller,
    required this.newCount,
    required this.onFollowing,
    required this.child,
  });

  final ScrollController controller;
  final int newCount;
  final ValueChanged<bool> onFollowing;
  final Widget child;

  static const _motion = RawMotion.timed(
    duration: Durations.short4,
    curve: Easing.standard,
  );

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawFollowEnd(
      controller: controller,
      alignment: Alignment.bottomCenter,
      onFollowingChanged: onFollowing,
      motion: _motion,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: RawSwap<bool>(
                value: details.isFollowing,
                motion: _motion,
                sizeMotion: RawMotion.none,
                clipBehavior: Clip.none,
                transitionBuilder: (context, details, child) =>
                    ScaleTransition(scale: details.presence, child: child),
                builder: (context, following) => following
                    ? const SizedBox.shrink()
                    : newCount == 0
                    ? FloatingActionButton.small(
                        heroTag: null,
                        tooltip: words.followEndLabel,
                        onPressed: details.toEnd,
                        child: const Icon(Icons.arrow_downward),
                      )
                    : FloatingActionButton.extended(
                        heroTag: null,
                        tooltip: words.followEndLabel,
                        onPressed: details.toEnd,
                        icon: const Icon(Icons.arrow_downward),
                        label: Text(words.newCountLabel(newCount)),
                      ),
              ),
            ),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// The ground of what one writes in a talk.
class _ComposerBox extends StatelessWidget {
  const _ComposerBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(28),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(padding: const EdgeInsets.all(4), child: child),
    ),
  );
}

/// The field of a talk, with the microphone while it is empty and the arrow
/// that sends once it is not.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onSend,
    required this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  void _send() {
    final text = controller.text;
    if (text.trim().isEmpty) return;
    onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, style = context.type.bodyLarge!;
    final w = context.words;
    return _ComposerBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
              child: RawEnterToSend(
                controller: controller,
                onSend: _send,
                child: RawTextField(
                  controller: controller,
                  focusNode: focusNode,
                  hintText: hint,
                  minLines: 1,
                  maxLines: 6,
                  style: style.copyWith(color: colors.onSurface),
                  cursorColor: colors.primary,
                  selectionColor: colors.primary.withValues(alpha: .3),
                  builder: (context, field) => RawTextFieldHint(
                    field: field,
                    hint: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final empty = controller.text.trim().isEmpty;
              return OnLastLine(
                style: style,
                room: 12,
                width: 48,
                child: empty && onVoice != null
                    ? IconButton(
                        tooltip: w.speak,
                        onPressed: onVoice,
                        icon: const Icon(Icons.mic_none),
                      )
                    : IconButton.filled(
                        tooltip: w.send,
                        onPressed: empty ? null : _send,
                        icon: const Icon(Icons.arrow_upward),
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The lists that open after an @ and a # in the field of a talk.
class _Mentions extends StatelessWidget {
  const _Mentions({required this.triggers, required this.child});

  final List<RawMentionTrigger> triggers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, type = context.type;
    return RawMentions(
      triggers: triggers,
      optionsPadding: const EdgeInsets.symmetric(vertical: 8),
      pieceStyle: (_) => TextStyle(
        color: colors.onSecondaryContainer,
        fontWeight: FontWeight.w500,
      ),
      pieceDecoration: (_) => BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(300),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Material(
          elevation: 3,
          color: colors.surfaceContainer,
          surfaceTintColor: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: list,
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Text(
          label,
          style: type.titleSmall?.copyWith(color: colors.primary),
        ),
      ),
      optionBuilder: (context, option, states) => ColoredBox(
        color: states.contains(WidgetState.focused)
            ? colors.onSurface.withValues(alpha: .1)
            : states.contains(WidgetState.hovered)
            ? colors.onSurface.withValues(alpha: .06)
            : Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            spacing: 12,
            children: [
              ?option.leading,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.title, style: type.bodyLarge),
                    if (option.subtitle case final subtitle?)
                      Text(
                        subtitle,
                        style: type.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      child: child,
    );
  }
}

/// The loudness of a spoken message, bar by bar.
class _Sound extends StatelessWidget {
  const _Sound({
    required this.levels,
    required this.position,
    required this.length,
    required this.onSeek,
  }) : level = null;

  const _Sound.recording(double this.level)
    : levels = const [],
      position = Duration.zero,
      length = Duration.zero,
      onSeek = null;

  final List<double> levels;
  final Duration position, length;
  final ValueChanged<Duration>? onSeek;
  final double? level;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _SoundPainter(
            details,
            heard: colors.primary,
            rest: colors.outlineVariant,
            rtl: rtl,
          ),
        );
    return switch (level) {
      final level? => RawSoundBars.recording(
        level: level,
        barExtent: 6,
        height: 32,
        builder: paint,
      ),
      null => RawSoundBars(
        levels: levels,
        position: position,
        duration: length,
        onSeek: onSeek,
        semanticLabel: context.words.voiceMessage,
        barExtent: 6,
        height: 32,
        builder: paint,
      ),
    };
  }
}

class _SoundPainter extends CustomPainter {
  const _SoundPainter(
    this.details, {
    required this.heard,
    required this.rest,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard, rest;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size, count = details.bars.length;
    final each = size.width / count;
    canvas
      ..save()
      ..clipRect(whole);
    for (final (i, level) in details.bars.indexed) {
      final at = (i + .5 - details.shift) * each;
      final share = (details.played * count - i).clamp(0.0, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(rtl ? size.width - at : at, size.height / 2),
            width: 3,
            height: math.max(3, size.height * level),
          ),
          const Radius.circular(2),
        ),
        Paint()..color = Color.lerp(rest, heard, share)!,
      );
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(whole.inflate(3), const Radius.circular(8)),
        Paint()
          ..color = heard
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_SoundPainter old) => true;
}

/// A message in its bubble, the reader's own at the end.
class _Bubble extends StatelessWidget {
  const _Bubble(
    this.text, {
    required this.own,
    required this.position,
    required this.sender,
    required this.time,
    required this.status,
  });

  final String text;
  final bool own;
  final RawChatRunPosition position;
  final String? sender;
  final DateTime? time;
  final RawChatStatus? status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, type = context.type, w = context.words;
    final starts =
        position == RawChatRunPosition.single ||
        position == RawChatRunPosition.first;
    final ends =
        position == RawChatRunPosition.single ||
        position == RawChatRunPosition.last;
    const round = Radius.circular(20), joined = Radius.circular(6);
    final ink = own ? colors.onPrimaryContainer : colors.onSurface;
    return Align(
      alignment: own
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: MergeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: own
                  ? colors.primaryContainer
                  : colors.surfaceContainerHigh,
              borderRadius: BorderRadiusDirectional.only(
                topStart: own || starts ? round : joined,
                bottomStart: own || ends ? round : joined,
                topEnd: !own || starts ? round : joined,
                bottomEnd: !own || ends ? round : joined,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  if (sender case final sender? when !own && starts)
                    Text(
                      sender,
                      style: type.labelLarge?.copyWith(color: colors.primary),
                    ),
                  Text(text, style: type.bodyLarge?.copyWith(color: ink)),
                  if (time case final time? when ends)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        Text(
                          w.clock(minuteOfDay(time)),
                          style: type.labelSmall?.copyWith(
                            color: ink.withValues(alpha: .75),
                          ),
                        ),
                        if (own && status != null)
                          Icon(
                            switch (status!) {
                              RawChatStatus.sending => Icons.schedule,
                              RawChatStatus.sent => Icons.done,
                              RawChatStatus.failed => Icons.error_outline,
                              _ => Icons.done_all,
                            },
                            size: 14,
                            color: ink.withValues(alpha: .75),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Words that come in where they stand.
class _FadesIn extends RawArrivalPainter {
  const _FadesIn();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    canvas.saveLayer(
      arrival.box.inflate(2),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, arrival.presence.clamp(0.0, 1.0)),
    );
    arrival.paint();
    canvas.restore();
  }
}

/// Out in the first half, in in the second.
Widget _fadesThrough(Animation<double> presence, Widget child) =>
    FadeTransition(
      opacity: CurvedAnimation(parent: presence, curve: const Interval(.5, 1)),
      child: child,
    );

/// A text with what went and what came in its place, line by line.
class _Change extends StatelessWidget {
  const _Change(this.lines);

  final List<RawCodeLine> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, style = context.type.bodyMedium!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: colors.surfaceContainerHigh,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final line in lines)
              ColoredBox(
                color: switch (line.change) {
                  RawLineChange.added => colors.primaryContainer,
                  RawLineChange.removed => colors.errorContainer.withValues(
                    alpha: .6,
                  ),
                  _ => Colors.transparent,
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  child: Text(
                    line.text,
                    style: switch (line.change) {
                      RawLineChange.added => style.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                      RawLineChange.removed => style.copyWith(
                        color: colors.onErrorContainer,
                        decoration: TextDecoration.lineThrough,
                      ),
                      _ => style,
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Whose hours went into something, in one bar; with a [legend] each part is
/// named under it.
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
    final colors = context.colors, text = context.kit.text(context);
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
            i < parts.length ? parts[i].color! : colors.surfaceContainerHighest;
        final active = details.active;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RawPartsMeterBar(
              child: Padding(
                // More to point at than the bar itself.
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SizedBox(
                  height: 12,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 2,
                    children: [
                      for (final (i, part) in all.indexed)
                        if (part.share > 0)
                          Expanded(
                            flex: math.max(1, (part.share * 1000).round()),
                            child: AnimatedOpacity(
                              opacity: active == null || active == i ? 1 : .3,
                              duration: Durations.short3,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colorOf(i),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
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
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      spacing: 8,
                      children: [
                        Icon(Icons.circle, size: 10, color: colorOf(i)),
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

/// Who worked on what, in Material's own table.
class _HoursTable extends StatelessWidget {
  const _HoursTable({
    required this.label,
    required this.projects,
    required this.rows,
  });

  final String label;
  final List<String> projects;
  final List<(String, List<int>)> rows;

  static int _sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final strong = context.type.labelLarge!;
    DataCell figure(int minutes, {bool total = false}) => DataCell(
      Text(
        minutes == 0 ? '–' : w.duration(minutes),
        maxLines: 1,
        softWrap: false,
        style: total ? strong : null,
      ),
    );
    return Card(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: DataTable(
              columnSpacing: 24,
              horizontalMargin: 16,
              dataRowMinHeight: 44,
              dataRowMaxHeight: double.infinity,
              columns: [
                DataColumn(label: Text(w.name)),
                for (final project in projects)
                  DataColumn(
                    numeric: true,
                    label: Text(c.projectName(project)),
                  ),
                DataColumn(numeric: true, label: Text(w.total)),
              ],
              rows: [
                for (final (who, minutes) in rows)
                  DataRow(
                    cells: [
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 12,
                          children: [
                            ExcludeSemantics(child: _Face(who, size: 28)),
                            Text(c.personName(who)),
                          ],
                        ),
                      ),
                      for (final minutes in minutes) figure(minutes),
                      figure(_sum(minutes), total: true),
                    ],
                  ),
                DataRow(
                  cells: [
                    DataCell(Text(w.everybody, style: strong)),
                    for (final i in projects.indexed)
                      figure(
                        _sum([for (final (_, minutes) in rows) minutes[i.$1]]),
                        total: true,
                      ),
                    figure(
                      _sum([for (final (_, minutes) in rows) _sum(minutes)]),
                      total: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The hours of a few days, one of them [lit]. A press on a day lights it,
/// where the page listens.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.lit,
    this.spoken,
    this.onPressed,
  });

  final String label;
  final List<String> names;

  /// The names as a screen reader hears them.
  final List<String>? spoken;
  final List<int> minutes;
  final int lit;
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, w = context.words;
    final most = math.max(1, minutes.fold(0, math.max));
    final small = context.type.labelMedium!;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        spacing: 6,
        children: [
          for (final (i, name) in names.indexed)
            Expanded(
              child: _Told(
                label: spoken?[i] ?? name,
                value: w.duration(minutes[i]),
                selected: onPressed == null ? null : i == lit,
                onTap: onPressed == null ? null : () => onPressed!(i),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    SizedBox(
                      height: 112,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          AnimatedFractionallySizedBox(
                            duration: context.still
                                ? Duration.zero
                                : Durations.medium2,
                            curve: Easing.standard,
                            widthFactor: 1,
                            heightFactor: minutes[i] == 0
                                ? 0
                                : (.16 + .84 * minutes[i] / most),
                            child: AnimatedContainer(
                              duration: context.still
                                  ? Duration.zero
                                  : Durations.short4,
                              decoration: BoxDecoration(
                                color: i == lit
                                    ? colors.primary
                                    : colors.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.fade,
                      style: small.copyWith(
                        color: i == lit
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// What a press on [child] does, told in words of its own: the focus a keyboard
/// gives it is heard with them.
class _Told extends StatelessWidget {
  const _Told({
    required this.label,
    this.value,
    this.hint,
    this.selected,
    this.checked,
    this.radius = 12,
    required this.onTap,
    required this.child,
  });

  final String label;
  final String? value, hint;
  final bool? selected, checked;
  final double radius;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: onTap != null && checked == null,
      label: label,
      value: value,
      hint: hint,
      selected: selected,
      checked: checked,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: ExcludeSemantics(child: child),
      ),
    ),
  );
}

/// How much of an estimate or a budget is gone; what goes over it has a colour
/// of its own.
class _Spent extends StatelessWidget {
  const _Spent(this.spent, {required this.of, this.track});

  final int spent, of;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final whole = math.max(1, math.max(spent, of));
    return ExcludeSemantics(
      child: SizedBox(
        height: 6,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            for (final (part, color) in [
              (math.min(spent, of), colors.primary),
              (math.max(0, spent - of), colors.error),
              (math.max(0, of - spent), track ?? colors.secondaryContainer),
            ])
              if (part > 0)
                Expanded(
                  flex: math.max(1, part * 1000 ~/ whole),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// How far a project is.
class _Steps extends StatelessWidget {
  const _Steps(this.names, {required this.now});

  final List<String> names;
  final int now;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, text = context.kit.text(context);
    final at = math.min(now, names.length - 1);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(child: Text(names[at], style: text.reading)),
              Text(
                RawWidgetsLocalizations.of(context)
                    .tourStepLabel(at + 1, names.length),
                style: text.small,
              ),
            ],
          ),
          Row(
            spacing: 4,
            children: [
              for (final i in names.indexed)
                Expanded(
                  child: SizedBox(
                    height: 4,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: i.$1 <= now
                            ? colors.primary
                            : colors.secondaryContainer,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A step that can't be taken back, slid to the end of its track.
class _Slide extends StatelessWidget {
  const _Slide({
    required this.label,
    required this.working,
    required this.done,
    required this.icon,
    required this.onConfirm,
  });

  final String label, working, done;
  final IconData icon;
  final Future<void> Function() onConfirm;

  static const _height = 56.0, _inset = 4.0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: RawSlideToConfirm(
      label: label,
      workingLabel: working,
      doneLabel: done,
      onConfirm: onConfirm,
      thumbExtent: _height,
      builder: (context, details) {
        final colors = context.colors;
        final busy =
            details.state == RawWorkState.working ||
            details.state == RawWorkState.done;
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: StadiumBorder(
              side: details.states.contains(WidgetState.focused)
                  ? BorderSide(color: colors.primary, width: 2)
                  : BorderSide.none,
            ),
            color: colors.primaryContainer,
          ),
          child: SizedBox(
            height: _height,
            child: LayoutBuilder(
              builder: (context, box) {
                final at = (box.maxWidth - _height) * details.progress;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _height + 4,
                        ),
                        child: Opacity(
                          opacity: busy ? 1 : (1 - details.progress),
                          child: Text(
                            details.label,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            style: context.type.labelLarge?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (details.isArmed)
                      PositionedDirectional(
                        end: _inset,
                        width: _height - 2 * _inset,
                        height: _height - 2 * _inset,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.primary, width: 2),
                          ),
                        ),
                      ),
                    PositionedDirectional(
                      start: _inset + at,
                      width: _height - 2 * _inset,
                      height: _height - 2 * _inset,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.primary,
                        ),
                        child: Center(
                          child: details.state == RawWorkState.working
                              ? SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: colors.onPrimary,
                                  ),
                                )
                              : Icon(
                                  details.state == RawWorkState.done
                                      ? Icons.check
                                      : icon,
                                  size: 22,
                                  color: colors.onPrimary,
                                ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    ),
  );
}

/// The tasks by their stage: columns a tone under the page, cards that rise
/// from them as they are carried.
class _Board extends StatelessWidget {
  const _Board({
    required this.label,
    required this.columns,
    required this.canMove,
    required this.onMove,
    required this.onOpen,
    required this.card,
  });

  final String label;
  final List<RawBoardColumn<Task>> columns;
  final bool Function(RawBoardMove<Task> move) canMove;
  final ValueChanged<RawBoardMove<Task>> onMove;
  final ValueChanged<Task> onOpen;
  final Widget Function(Task task) card;

  static final _round = BorderRadius.circular(12);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, type = context.type;
    return LayoutBuilder(
      builder: (context, box) {
        const gaps = 36.0;
        final least = leastStage(context);
        // Where the stages don't all fit, they go on to the window's edges.
        final over = box.maxWidth >= 4 * least + gaps
            ? 0.0
            : _Page.marginOf(context);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -over,
              right: -over,
              top: 0,
              bottom: 0,
              child: RawBoard<Task>(
                padding: EdgeInsets.symmetric(horizontal: over),
                semanticLabel: label,
                columns: columns,
                columnWidth: math.max(
                  least,
                  ((box.maxWidth - gaps) / 4).floorToDouble(),
                ),
                columnSpacing: 12,
                itemSpacing: 8,
                itemsPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                keyOf: (task) => task.id,
                labelOf: (task) => context.words.text(task.title),
                canMove: canMove,
                onMove: onMove,
                onActivate: onOpen,
                motion: const RawMotion.timed(
                  duration: Durations.medium2,
                  curve: Easing.standard,
                ),
                slotBuilder: (context) => DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: _round,
                    color: colors.primary.withValues(alpha: .1),
                  ),
                ),
                columnBuilder: (context, column, cards) => AnimatedContainer(
                  duration: context.still ? Duration.zero : Durations.short4,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    // The column a card would go to stands out.
                    color: column.isTarget
                        ? colors.surfaceContainerHighest
                        : colors.surfaceContainerLow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          12,
                          8,
                          10,
                        ),
                        child: Row(
                          spacing: 8,
                          children: [
                            Flexible(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  column.column.label,
                                  style: type.titleSmall,
                                ),
                              ),
                            ),
                            Text(
                              context.words.number(column.count),
                              style: type.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(child: cards),
                    ],
                  ),
                ),
                itemBuilder: (context, task, details) => AnimatedBuilder(
                  animation: details.lift,
                  builder: (context, child) {
                    final states = details.states;
                    final up = context.still
                        ? (details.isDragged ? 1.0 : 0.0)
                        : details.lift.value.clamp(0.0, 1.0);
                    return Material(
                      elevation: 6 * up,
                      color: Color.alphaBlend(
                        colors.onSurface.withValues(
                          alpha: details.isDragged
                              ? 0
                              : states.contains(WidgetState.pressed)
                              ? .1
                              : states.contains(WidgetState.hovered)
                              ? .05
                              : 0,
                        ),
                        colors.surface,
                      ),
                      surfaceTintColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: _round,
                        side: states.contains(WidgetState.focused)
                            ? BorderSide(color: colors.primary, width: 2)
                            : BorderSide.none,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(width: double.infinity, child: child),
                      ),
                    );
                  },
                  child: card(task),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A card of the tour, beside what it speaks of.
class _TourCard extends StatelessWidget {
  const _TourCard(this.tour, this.step);

  final RawTourDetails tour;
  final (String, String) step;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final text = context.kit.text(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Material(
        elevation: 3,
        color: context.colors.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  key: ValueKey(tour.step),
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(tour.stepLabel, style: text.small),
                      Text(step.$1, style: context.type.titleLarge),
                      Text(step.$2, style: text.quiet),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: 4,
                children: [
                  if (!tour.isLast)
                    TextButton(
                      key: const ValueKey('skip'),
                      onPressed: tour.skip,
                      child: Text(words.tourSkipButtonLabel),
                    ),
                  if (tour.back != null)
                    TextButton(
                      key: const ValueKey('back'),
                      onPressed: tour.back,
                      child: Text(words.backButtonTooltip),
                    ),
                  // Keyed, so it keeps the focus as Next turns to Done.
                  FilledButton(
                    key: const ValueKey('next'),
                    autofocus: true,
                    onPressed: tour.next,
                    child: Text(
                      tour.isLast
                          ? words.doneButtonLabel
                          : words.tourNextButtonLabel,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
