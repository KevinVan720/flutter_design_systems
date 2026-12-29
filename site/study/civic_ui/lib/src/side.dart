part of '../stint_civic.dart';

/// The dark band over a wide window: whose service this is, the way to search
/// it, and what can be begun.
class _Masthead extends StatelessWidget {
  const _Masthead();

  @override
  Widget build(BuildContext context) {
    final desk = context.desk, w = context.words;
    final t = context.civicTheme;
    return ColoredBox(
      color: _bandOf(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 64,
            child: Padding(
              // The name begins where the places do.
              padding: const EdgeInsetsDirectional.only(
                start: CivicSpacing.s8,
                end: CivicSpacing.s20,
              ),
              child: Row(
                children: [
                  _BandLink(
                    const Icon(LucideIcons.clipboardList),
                    'Stint',
                    onPressed: () => desk.go(Place.today),
                  ),
                  const Spacer(),
                  _BandLink(
                    key: desk.commandSpot,
                    const Icon(LucideIcons.search),
                    w.searchOrAsk,
                    keys: stintShortcut(context, LogicalKeyboardKey.keyK),
                    onPressed: desk.openSearch,
                  ),
                  Builder(
                    builder: (anchor) => _BandLink(
                      const Icon(LucideIcons.plus),
                      w.startNew,
                      onPressed: () => desk.startNew(anchor),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: CivicTopBar.ruleHeight,
            width: double.infinity,
            child: ColoredBox(color: t.action),
          ),
        ],
      ),
    );
  }
}

/// Words on the band that can be pressed, after their sign.
class _BandLink extends StatelessWidget {
  const _BandLink(
    this.icon,
    this.label, {
    super.key,
    this.keys,
    required this.onPressed,
  });

  final Widget? icon;
  final String label;
  final String? keys;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) {
      final t = context.civicTheme, onBand = _onBandOf(context);
      final focused = states.contains(WidgetState.focused);
      final ink = focused ? t.onFocus : onBand;
      final lit =
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.pressed);
      final style = context.kit.text(context).name.copyWith(color: ink);
      return ColoredBox(
        color: focused ? t.focus : t.focus.withValues(alpha: 0),
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: CivicSpacing.s12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s8,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(size: 20, color: ink),
                    child: icon,
                  ),
                Text(
                  label,
                  maxLines: 1,
                  style: style.copyWith(
                    decoration: lit ? TextDecoration.underline : null,
                    decorationColor: ink,
                    decorationThickness: 2,
                  ),
                ),
                if (keys case final keys?)
                  Text(
                    keys,
                    textDirection: TextDirection.ltr,
                    style: context.kit
                        .text(context)
                        .quiet
                        .copyWith(color: ink.withValues(alpha: .8)),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Everything there is to open, in a column of its own: the places, the
/// projects and the chats, each with what is new in it.
class _SideList extends StatelessWidget {
  const _SideList();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final kit = context.kit, needs = crew.needs.length;
    Widget heading(String title, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.only(
        start: CivicSpacing.s20,
        top: CivicSpacing.s16,
        // Its sign ends where the counts do.
        end: CivicSpacing.s4,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: kit.text(context).heading),
            ),
          ),
          _Sign(LucideIcons.plus, label: add, onPressed: act),
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 264 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    vertical: CivicSpacing.s16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final place in const [
                        Place.today,
                        Place.tasks,
                        Place.time,
                      ])
                        _SideRow(
                          w.nameOf(place),
                          mark: kit.sign(signOfPlace(place), size: 20),
                          open: c.place == place,
                          count: place == Place.today ? needs : 0,
                          waits: true,
                          counted: w.questionCount(needs),
                          onPressed: () => host.go(place),
                        ),
                      heading(w.projects, w.newProject, host.newProject),
                      for (final project in c.projects)
                        _SideRow(
                          c.projectName(project.id),
                          mark: Icon(_signOf(context, project.id), size: 20),
                          open:
                              c.place == Place.projects &&
                              c.openedProject == project.id,
                          count: crew.roomOf(project.id).unread,
                          counted: w.unreadCount(
                            crew.roomOf(project.id).unread,
                          ),
                          onPressed: () => host.openRoom(project.id),
                        ),
                      _SideRow(
                        w.allProjects,
                        mark: kit.sign(StudioSign.projects, size: 20),
                        open:
                            c.place == Place.projects &&
                            c.openedProject == null,
                        onPressed: () => host.go(Place.projects),
                      ),
                      heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                      CivicAnimatedRows<Talk>(
                        items: crew.chats,
                        keyOf: (talk) => talk.id,
                        itemBuilder: (context, talk) {
                          final agent = switch (talk.only) {
                            final who? => agentOf(who),
                            null => null,
                          };
                          return _SideRow(
                            agent?.name ?? crew.titleOf(talk),
                            mark: TalkFace(talk, size: 24),
                            open:
                                c.place == Place.chats &&
                                c.openedChat == talk.id,
                            count: talk.unread,
                            counted: w.unreadCount(talk.unread),
                            state: agent == null
                                ? null
                                : crew.stateOf(agent.id),
                            onPressed: () => host.openTalk(talk.id),
                          );
                        },
                      ),
                      if (c.place == Place.chats &&
                          (c.openedChat == null || c.openedChat == 'new'))
                        _SideRow(
                          w.newChat,
                          mark: kit.sign(StudioSign.write, size: 20),
                          open: true,
                          onPressed: host.newChat,
                        ),
                    ],
                  ),
                ),
              ),
              _SideRow(
                c.personName('maya'),
                spoken: '${w.settings}, ${c.personName('maya')}',
                mark: const _Face('maya', size: 28),
                open: c.place == Place.settings,
                high: 56,
                end: kit.sign(StudioSign.settings, size: 20),
                onPressed: () => host.go(Place.settings),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One of them: its mark, its name, and at the end what an agent is at and how
/// much is new. What is open is white, with a heavy bar at its start.
class _SideRow extends StatelessWidget {
  const _SideRow(
    this.label, {
    required this.mark,
    required this.open,
    required this.onPressed,
    this.count = 0,
    this.waits = false,
    this.counted,
    this.state,
    this.end,
    this.spoken,
    this.high = 44,
  });

  final String label;
  final Widget mark;
  final bool open;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words.
  final int count;
  final String? counted;

  /// Whether that waits for Maya.
  final bool waits;

  /// What an agent is at.
  final RawWorkState? state;
  final Widget? end;
  final String? spoken;
  final double high;

  @override
  Widget build(BuildContext context) {
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return StintOpenRow(
      open: open,
      child: RawButton(
        onPressed: onPressed,
        selected: open,
        semanticSelected: open,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) {
          final t = context.civicTheme, text = context.kit.text(context);
          final focused = states.contains(WidgetState.focused);
          final lit =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final ink = focused ? t.onFocus : t.textPrimary;
          return Container(
            constraints: BoxConstraints(minHeight: high),
            // The bar that goes with the yellow, as under a link of Civic's.
            foregroundDecoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: focused ? t.focusBar : t.focusBar.withValues(alpha: 0),
                  width: CivicMetrics.bar,
                ),
              ),
            ),
            decoration: BoxDecoration(
              color: focused
                  ? t.focus
                  : open
                  ? t.background
                  : null,
              border: BorderDirectional(
                start: BorderSide(
                  color: open
                      ? (focused ? t.onFocus : t.action)
                      : t.action.withValues(alpha: 0),
                  width: 6,
                ),
              ),
            ),
            padding: const EdgeInsetsDirectional.only(
              start: 14,
              end: CivicSpacing.s16,
            ),
            child: Row(
              spacing: CivicSpacing.s12,
              children: [
                SizedBox(
                  width: 24,
                  child: IconTheme.merge(
                    data: IconThemeData(color: ink),
                    child: Center(child: mark),
                  ),
                ),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (open ? text.name : text.body).copyWith(
                      color: ink,
                      decoration: lit ? TextDecoration.underline : null,
                      decorationColor: ink,
                      decorationThickness: 2,
                    ),
                  ),
                ),
                if (marked)
                  CivicWorkMark(
                    state: state!,
                    size: 24,
                    // In the words' ink on the yellow.
                    style: focused
                        ? CivicStyle(
                            foregroundColor: WidgetStatePropertyAll(ink),
                            sideColor: WidgetStatePropertyAll(
                              ink.withValues(alpha: .25),
                            ),
                          )
                        : null,
                  ),
                if (count > 0) _Count(count, waits: waits, label: ''),
                if (end case final end?)
                  IconTheme.merge(
                    data: IconThemeData(color: ink),
                    child: end,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
