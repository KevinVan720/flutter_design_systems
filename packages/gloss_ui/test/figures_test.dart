// Gloss's own figures, in a language with digits of its own.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => GlossApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: glossLoadFonts,
    parts: {
      'one-time code': () => const GlossOtpField(semanticLabel: 'Code'),
      'line chart': () => const GlossLineChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          GlossSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'area chart': () => const GlossAreaChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          GlossSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'bar chart': () => const GlossBarChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          GlossSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'pie chart': () => const GlossPieChart(
        slices: [GlossSlice('Photos', 40), GlossSlice('Music', 25)],
        semanticLabel: 'Storage',
      ),
      'stepper': () => GlossStepper(value: 12, onChanged: (_) {}),
      'slider': () =>
          GlossSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'counter': () => const GlossCounter(value: 1284),
      'avatar group': () => const GlossAvatarGroup(
        avatars: [
          GlossAvatar(name: 'Ana Diaz'),
          GlossAvatar(name: 'Ben Lund'),
          GlossAvatar(name: 'Cleo Maas'),
          GlossAvatar(name: 'Dov Reed'),
          GlossAvatar(name: 'Eli Young'),
          GlossAvatar(name: 'Fay Brook'),
        ],
        max: 3,
      ),
      'badge': () => const GlossBadge(count: 12),
      'meter': () => const GlossMeter(value: .4, label: Text('Storage')),
      'meter of parts': () => const GlossMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'progress bar': () =>
          const GlossProgressBar(value: .4, semanticLabel: 'Storage'),
      'gauge': () => const GlossGauge(value: .4),
      'heatmap': () => const GlossHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'range slider': () => GlossRangeSlider(
        values: const GlossRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => GlossRating(value: 3, onChanged: (_) {}),
      'pagination': () =>
          GlossPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const GlossStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        currentStep: 1,
      ),
    },
  );
}
