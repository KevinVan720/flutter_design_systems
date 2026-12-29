part of 'generate.dart';

// The Adjust section of Stint, a component's page and a preset's page: a look's
// settings as sliders (adjust.js).

/// The settings of each look that has some, which build.sh reads from the looks'
/// lists (examples/tool/site_adjust.dart) before it generates the pages.
final adjustable = () {
  final file = File.fromUri(site.uri.resolve('../build/site-adjust.json'));
  return file.existsSync()
      ? readJson(file.uri).cast<String, Json>()
      : <String, Json>{};
}();

/// Which setting is seen on which component's page (tool/adjust_acts.mjs).
final _acts = () {
  final file = File.fromUri(site.uri.resolve('adjust_acts.json'));
  return file.existsSync() ? readJson(file.uri) : <String, dynamic>{};
}();

/// Writes `adjust/<look>.json`: the settings, each style's own values and where
/// which setting is seen.
void renderAdjust() {
  for (final MapEntry(key: id, value: settings) in adjustable.entries) {
    write(
      File.fromUri(output.uri.resolve('adjust/$id.json')),
      jsonEncode({
        ...settings,
        'acts': {
          for (final MapEntry(key: slug, :value)
              in ((_acts[id] as Json?) ?? const {}).entries)
            slug: (value! as Json)['seen'],
        },
      }),
    );
  }
}

/// The section, which adjust.js fills: hidden until it does. [density] is the
/// page's own control for it, where it has one. [folded], it opens from its
/// title, which names the settings, or says how many are changed. In a window
/// too small for it and an example it docks at the foot, where Done closes it.
/// [opens], the page's component opens something.
String adjustSection({
  String density = '',
  bool folded = false,
  bool opens = false,
  String heading = 'h3',
}) {
  const reset =
      '<button type="button" class="adjust-reset" hidden>Reset</button>';
  final bar =
      '<div class="adjust-bar">${folded ? reset : ''}<button type="button" class="adjust-done">Done</button></div>';
  final body = '<div class="adjust-rows"></div>$density$bar';
  return folded
      ? '<details class="adjust" id="adjust"${opens ? ' data-opens' : ''} hidden><summary><span class="prow-label">Adjust</span><span class="adjust-count"></span></summary><div class="adjust-body"><div class="sg-head"><h2 class="sg-title">Adjust</h2></div>$body</div></details>'
      : '<div class="adjust sgroup" id="adjust" hidden><div class="sg-head"><$heading class="sg-title">Adjust</$heading>$reset</div>$body</div>';
}
