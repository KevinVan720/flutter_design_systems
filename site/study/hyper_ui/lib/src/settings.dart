part of '../stint_hyper.dart';

extension _Settings on _WorkspaceState {
  Future<void> signOut() async {
    final yes = await showHyperDialog<bool>(
      context: context,
      isAlert: true,
      builder: (ctx) => HyperDialog(
        title: Text(w.signOutMessage),
        actions: [
          HyperButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          HyperButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(w.signOut),
          ),
        ],
      ),
    );
    if (yes == true && mounted) c.signIn(false);
  }

  Widget settings() {
    final p = c.settings;
    final me = c.personName('maya');
    Widget tile(HyperIconData icon, Color color) =>
        HyperTile(icon: HyperIcon(icon), color: color);
    return screen(
      title: w.settings,
      reading: true,
      slivers: (width) => [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              HyperListGroup(
                children: [
                  HyperListTile(
                    leading: face('maya', size: 48),
                    title: Text(me),
                    subtitle: Text(w.teamName),
                    trailing: HyperButton(
                      size: HyperButtonSize.small,
                      onPressed: signOut,
                      child: Text(w.signOut),
                    ),
                  ),
                ],
              ),
              HyperListGroup(
                children: [
                  _Choice(
                    leading: tile(HyperIcons.moon, const Color(0xFF7667F8)),
                    name: w.appearance,
                    value: w.appearanceName(p.appearance),
                    entries: [
                      for (final a in Appearance.values)
                        HyperMenuEntry(
                          label: w.appearanceName(a),
                          checked: a == p.appearance,
                          onPressed: () => p.update(() => p.appearance = a),
                        ),
                    ],
                  ),
                  _Choice(
                    leading: tile(HyperIcons.type, const Color(0xFF3482FF)),
                    name: w.textSize,
                    value: p.scale == null ? w.system : w.percent(p.scale!),
                    entries: [
                      for (final n in const [null, 1.0, 1.5, 2.0])
                        HyperMenuEntry(
                          label: n == null ? w.system : w.percent(n),
                          checked: n == p.scale,
                          onPressed: () => p.update(() => p.scale = n),
                        ),
                    ],
                  ),
                  _Choice(
                    leading: tile(HyperIcons.globe, const Color(0xFF17B26A)),
                    name: w.languageLabel,
                    value: p.language.nativeName,
                    entries: [
                      for (final l in StintLanguage.values)
                        HyperMenuEntry(
                          label: l.nativeName,
                          checked: l == p.language,
                          onPressed: () => p.update(() => p.language = l),
                        ),
                    ],
                  ),
                ],
              ),
              HyperCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Row(
                      spacing: 14,
                      children: [
                        tile(HyperIcons.target, const Color(0xFFFF6700)),
                        Expanded(
                          child: Text(
                            w.weekTarget,
                            style: theme.textTheme.bodyStrong,
                          ),
                        ),
                        Text(
                          w.duration(p.weekTarget),
                          style: theme.textTheme.secondary,
                        ),
                      ],
                    ),
                    HyperSlider(
                      value: p.weekTarget / 60,
                      min: 5,
                      max: 60,
                      divisions: 55,
                      label: w.duration(p.weekTarget),
                      semanticLabel: w.weekTarget,
                      onChanged: (hours) =>
                          p.update(() => p.weekTarget = (hours * 60).round()),
                    ),
                  ],
                ),
              ),
              HyperListGroup(
                header: Text(w.about),
                children: [
                  HyperListTile(
                    leading: tile(
                      HyperIcons.infoFilled,
                      const Color(0xFF9AA0A8),
                    ),
                    title: const Text('Stint'),
                    subtitle: Text(w.aboutDetail),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
