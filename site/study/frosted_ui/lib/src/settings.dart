part of '../stint_frosted.dart';

extension _Settings on _WorkspaceState {
  Future<void> signOut() async {
    final result = await FrostedDialog.show(
      context,
      title: w.signOutMessage,
      confirmLabel: w.signOut,
      cancelLabel: w.cancel,
      isDestructiveAction: true,
    );
    if (mounted && result == true) c.signIn(false);
  }

  /// What Maya sets for herself. What an agent may do stands on its own page,
  /// and a line here leads there.
  Widget settings() {
    final s = c.settings, crew = c.crew, phone = context.isPhone;
    final appearance = _Section(
      title: 'Display',
      child: _Lines([
        _SettingLine(
          w.appearance,
          _PickOne<Appearance>(
            label: w.appearance,
            value: s.appearance,
            options: [
              for (final a in Appearance.values) (a, w.appearanceName(a)),
            ],
            onChanged: (a) => s.update(() => s.appearance = a),
          ),
        ),
        _SettingLine(
          w.textSize,
          _PickOne<double>(
            label: w.textSize,
            value: s.scale ?? 0,
            options: [
              (0, w.system),
              for (final n in [1.0, 1.5, 2.0]) (n, w.percent(n)),
            ],
            onChanged: (n) => s.update(() => s.scale = n == 0 ? null : n),
          ),
        ),
        _SettingLine(
          w.density,
          _PickOne<FrostedDensity>(
            label: w.density,
            value: widget.density,
            options: [
              (FrostedDensity.compact, w.compact),
              (FrostedDensity.standard, w.standard),
              (FrostedDensity.comfortable, w.comfortable),
            ],
            onChanged: widget.chooseDensity,
          ),
        ),
        _SettingLine(
          w.languageLabel,
          _PickOne<StintLanguage>(
            label: w.languageLabel,
            value: s.language,
            options: [for (final l in StintLanguage.values) (l, l.nativeName)],
            onChanged: (l) => s.update(() => s.language = l),
          ),
        ),
      ]),
    );
    final notices = _Section(
      title: 'Tell me when',
      child: _Lines([
        for (final (i, what) in _notices.indexed)
          FrostedSwitchRow(
            label: Text(what),
            value: told.contains(i),
            onChanged: (on) => tell(i, on: on),
          ),
      ]),
    );
    final account = _Section(
      title: w.account,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          spacing: 12,
          children: [
            const _Face('maya', size: 44),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.personName('maya'), style: context.type.titleMedium),
                  _Facts([c.roleOf('maya'), w.teamName]),
                ],
              ),
            ),
            FrostedButton.glass(
              size: FrostedButtonSize.small,
              onPressed: signOut,
              child: Text(w.signOut),
            ),
          ],
        ),
      ),
    );
    final target = _Section(
      title: w.weekTarget,
      trailing: Text(
        w.duration(s.weekTarget),
        style: context.type.titleMedium.tabular,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: FrostedSlider(
          semanticLabel: w.weekTarget,
          value: s.weekTarget / 60,
          min: 5,
          max: 45,
          onChanged: (hours) =>
              s.update(() => s.weekTarget = hours.round() * 60),
        ),
      ),
    );
    final helpers = _Section(
      title: 'What the agents may do',
      child: _Lines([
        for (final agent in agents)
          FrostedListTile(
            leading: _Face(agent.id),
            title: Text(agent.name),
            meta: Text(_allowed(crew.rules[agent.id]!), maxLines: 3),
            onPressed: () => showAgent(agent.id),
          ),
      ]),
    );
    final about = _Section(
      title: w.about,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Text(
            'This is a demo. The agents follow a script, and nothing you '
            'write leaves this page.',
            style: context.quietStyle,
          ),
          FrostedButton.glass(
            size: FrostedButtonSize.small,
            icon: const Icon(LucideIcons.signpost),
            onPressed: takeTour,
            child: Text(w.takeTour),
          ),
        ],
      ),
    );
    // Not in a phone's bar: it opens from Today, and goes back there.
    final settings = page(
      w.settings,
      _TwoColumns(
        phone ? [account, appearance, notices] : [appearance, notices],
        phone ? [target, helpers, about] : [account, target, helpers, about],
      ),
      leading: phone
          ? _IconAct(
              icon: LucideIcons.chevronLeftDir,
              label: w.back,
              act: () => go(Place.today),
            )
          : null,
      actions: phone ? const [] : null,
    );
    if (!phone) return settings;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) go(Place.today);
      },
      child: RawRoutePresentationScope(
        presentation: RawRoutePresentation.pushed,
        child: settings,
      ),
    );
  }

  /// Opens the page about an agent: its rules, its routines and its week.
  Future<void> showAgent(String agent) async {
    if (!await mayLeave() || !mounted) return;
    about = agent;
    c.navigate(Place.chats);
    c.crew.chatWith([agent]);
  }
}

const _notices = [
  'An agent has a question',
  'Somebody mentions me',
  'A task I gave away is done',
  'The day is over, with what happened in it',
];

/// What an agent asks about first: "Asks before it may: change a text".
String _allowed(List<(String, Rule)> rules) {
  final asks = [
    for (final (what, rule) in rules)
      if (rule == Rule.ask) '${what[0].toLowerCase()}${what.substring(1)}',
  ];
  return asks.isEmpty ? 'Never asks first' : 'Asks first to ${asks.join(', ')}';
}

/// Lines under each other with a rule between them.
class _Lines extends StatelessWidget {
  const _Lines(this.lines);
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, line) in lines.indexed) ...[
        if (i > 0) const _Hairline(),
        line,
      ],
    ],
  );
}

/// A setting's name and the control that changes it.
class _SettingLine extends StatelessWidget {
  const _SettingLine(this.name, this.control);
  final String name;
  final Widget control;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 52),
    child: Row(
      spacing: 12,
      children: [
        Expanded(child: Text(name, style: context.rowStyle)),
        control,
      ],
    ),
  );
}
