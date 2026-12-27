import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_hyper_design/design/theme.dart';
import 'package:ui_core/ui_core.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/detail.dart';
part 'src/viewer.dart';
part 'src/projects.dart';
part 'src/time.dart';
part 'src/report.dart';
part 'src/assistant.dart';
part 'src/settings.dart';

/// Opens the standalone app and the documentation site's embed with the
/// look's bundled face.
Future<Widget> openStintHyperDesign(StintLaunch launch) async {
  await hyperLoadFonts();
  return StintHyperDesign(launch: launch);
}

class StintHyperDesign extends StatefulWidget {
  const StintHyperDesign({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintHyperDesign> createState() => _StintHyperDesignState();
}

class _StintHyperDesignState extends State<StintHyperDesign> {
  late final model = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  final workspace = GlobalKey<_WorkspaceState>();

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model.settings,
    builder: (context, _) {
      final settings = model.settings;
      HyperThemeData themed(Brightness brightness) {
        final theme = siteTheme(settings.preset, settings.accent, brightness);
        return settings.compact
            ? theme.copyWith(density: RawDensity.compact)
            : theme;
      }

      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          // Stint writes its times on the 24-hour clock.
          alwaysUse24HourFormat: true,
          textScaler: settings.scale == null
              ? MediaQuery.textScalerOf(context)
              : TextScaler.linear(settings.scale!),
        ),
        child: HyperApp(
          theme: themed(Brightness.light),
          darkTheme: themed(Brightness.dark),
          brightness: switch (settings.appearance) {
            Appearance.system => null,
            Appearance.light => Brightness.light,
            Appearance.dark => Brightness.dark,
          },
          title: 'Stint',
          debugShowCheckedModeBanner: false,
          locale: settings.language.locale,
          supportedLocales: StintLanguage.locales,
          home: _Workspace(key: workspace, model: model),
          builder: (context, child) => StintTapTargets(
            settings: settings,
            child: RawCommandShortcut(
              onOpen: () => workspace.currentState?.palette(),
              child: CallbackShortcuts(
                bindings: {
                  for (final meta in [false, true])
                    SingleActivator(
                      LogicalKeyboardKey.keyS,
                      meta: meta,
                      control: !meta,
                    ): () =>
                        workspace.currentState?.save(),
                },
                child: child!,
              ),
            ),
          ),
        ),
      );
    },
  );
}

bool _touch(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch;

class _Workspace extends StatefulWidget {
  const _Workspace({super.key, required this.model});
  final StintController model;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
