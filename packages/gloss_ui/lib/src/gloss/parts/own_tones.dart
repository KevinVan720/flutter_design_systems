/// Gloss's fixed tones in a theme's colours.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

final Map<(Color, Color, bool), Color> _known = {};

Color _once(Color of, Color tone, bool gel, Color Function() make) {
  final key = (of, tone, gel);
  final known = _known[key];
  if (known != null) return known;
  // A theme on its way to another asks for many it never needs again.
  if (_known.length >= 256) _known.clear();
  return _known[key] = make();
}

GlossColors _own(GlossColors c) => c.brightness == Brightness.light
    ? const GlossColors.light()
    : const GlossColors.dark();

/// [tone], one of Gloss's neutral colours, in the hue of [c]'s plain controls
/// and as light as before.
Color glossInFinish(GlossColors c, Color tone) =>
    c.pearlBottom == _own(c).pearlBottom
    ? tone
    : _once(
        c.pearlBottom,
        tone,
        false,
        () =>
            RawNeutralTones.of(c.pearlBottom)
                .tone(RawHct.fromColor(tone).tone)
                .withValues(alpha: tone.a),
      );

/// [tone], one of Gloss's jade tints, in the hue of [c]'s accent colour, as
/// light and as strong as before.
Color glossInGel(GlossColors c, Color tone) => c.jade == _own(c).jade
    ? tone
    : _once(c.jade, tone, true, () {
        final own = RawHct.fromColor(tone);
        return RawHct.fromColor(c.jade)
            .withChroma(own.chroma)
            .withTone(own.tone)
            .toColor()
            .withValues(alpha: tone.a);
      });
