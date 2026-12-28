part of '../stint_pixel_art.dart';

/// A companion drawn at one size, half of it: the other half is its mirror. One
/// character an art pixel: `k` its edge, `l` its light, `f` its face, `s` its
/// shade, `w` white, `e` the dark of a screen, `a` and `b` a beak and its shade.
typedef _Half = List<String>;

/// The companions, each drawn anew at three sizes rather than scaled: the pixels
/// of a small face are as large as the ones round it.
const _companions = <String, Map<int, _Half>>{
  // An owl whose ears are quills.
  'quill': {
    24: [
      '..k.........',
      '.klk........',
      '.kllk...kkkk',
      '.kflfkkkllll',
      '.kfflfflffff',
      '.kffffffffff',
      'kfffkkkkffff',
      'kffkwwwwkfff',
      'kfkwwwwwwkff',
      'kfkwwkkwwkfa',
      'kfkwwkkwwkaa',
      'kfkwwwwwwkaa',
      'kffkwwwwkfab',
      'kfffkkkkfffb',
      'kfffffffffff',
      'ksfffflwwwww',
      'ksslfflwwwww',
      'ksslsflwsswl',
      'kssssflwwwws',
      '.kssssflwwww',
      '.kksssfflwww',
      '...kksssffff',
      '.....kkkkkkk',
      '........aak.',
    ],
    16: [
      '.k......',
      'klk..kkk',
      'kllkklll',
      'kflfffff',
      'kfwwwfff',
      'kwwwwwff',
      'kwwkkwfa',
      'kwwkkwaa',
      'kfwwwfab',
      'kfffffff',
      'ksfflwww',
      'kssflwsw',
      'ksssfwww',
      '.kksfflw',
      '...kkkkk',
      '.....aak',
    ],
    10: [
      'k....',
      'klkkk',
      'kflll',
      'kwwkf',
      'kwkka',
      'kwwkb',
      'kffff',
      'ksfww',
      '.ksfw',
      '..kkk',
    ],
  },
  // An adding machine with a screen for a face, and what it counts under it.
  'tally': {
    24: [
      '..........kk',
      '..........kw',
      '..........kk',
      '...........k',
      '..kkkkkkkkkk',
      '.kllllllllll',
      '.klfffffffff',
      '.klfkkkkkkkk',
      'kklkeeeeeeee',
      'kfkkeewweeee',
      'kfkkeewweeee',
      'kskkeewweeee',
      'kkkkeeeewwee',
      '.klkeeeeeeww',
      '.klfkkkkkkkk',
      '.klfffffffff',
      '.kffkwfkwfkw',
      '.kffkwfkwfkw',
      '.kffkwfkwfkw',
      '.ksfffffffff',
      '.kssssssssss',
      '..kkkkkkkkkk',
      '....kssk....',
      '....kkkk....',
    ],
    16: [
      '......kk',
      '......kw',
      '.kkkkkkk',
      'klllllll',
      'kfkkkkkk',
      'kfkeeeee',
      'kfkewwee',
      'kfkewwee',
      'kfkeeeew',
      'kfkkkkkk',
      'kfffffff',
      'kfkwkwkw',
      'kfkwkwkw',
      'ksssssss',
      '.kkkkkkk',
      '..kkk...',
    ],
    10: [
      '....k',
      '.kkkk',
      'kllll',
      'kkkkk',
      'kewee',
      'kewee',
      'kkkkk',
      'kfwfw',
      'kssss',
      '.kkkk',
    ],
  },
  // The pin of a map, which stands where something is to happen.
  'pin': {
    24: [
      '.......kkkkk',
      '.....kklllll',
      '....klllffff',
      '...kllffffff',
      '..kllfffffff',
      '..klffffffff',
      '.kllfkkkffff',
      '.klfkwwwkfff',
      '.klkwwwwwkff',
      '.klkwwkkwkff',
      '.kfkwwkkwkff',
      '.kfkwwwwwkff',
      '.kffkwwwkfff',
      '.ksffkkkffff',
      '.ksfffffffkf',
      '..ksfffffkkk',
      '..kssfffffff',
      '...kssffffff',
      '....kssfffff',
      '.....kssffff',
      '......ksssff',
      '.......kssss',
      '........kkss',
      '..........kk',
    ],
    16: [
      '....kkkk',
      '..kkllll',
      '.kllffff',
      '.klfffff',
      'klffffff',
      'klfwwwff',
      'kffwkkff',
      'kffwkkff',
      'kffwwwff',
      'ksfffffk',
      'ksffffkk',
      '.kssffff',
      '..kssfff',
      '...kssff',
      '....kkss',
      '......kk',
    ],
    10: [
      '..kkk',
      '.klll',
      'klfff',
      'kfwwf',
      'kfwkf',
      'kffff',
      'ksffk',
      '.ksff',
      '..kss',
      '...kk',
    ],
  },
};

/// A companion's own colours in the look's.
PixelRamp _rampOf(PixelColors c, String agent) => switch (agent) {
  'quill' => c.info,
  'tally' => c.warning,
  _ => c.danger,
};

/// An agent, one of the studio's companions, about [art] art pixels large.
class _Companion extends StatelessWidget {
  const _Companion(this.agent, {required this.art});

  final String agent;
  final int art;

  @override
  Widget build(BuildContext context) {
    final c = context.px.colors, ramp = _rampOf(c, agent);
    final sizes = _companions[agent]!;
    final drawn = sizes.keys.firstWhere(
      // The nearest: a face a little smaller than its letters would be is not one
      // of half its size.
      (size) => size <= art + 3,
      orElse: () => 10,
    );
    final beak = agent == 'quill' ? c.warning : ramp;
    // In one light ink a face and its lines would be one: the lines are the
    // ground's then. The eyes are the lightest there is.
    final light = ramp.face.computeLuminance();
    final line = light > .7 && ramp.edge.computeLuminance() > light - .1
        ? ramp.onFace
        : ramp.edge;
    final eyes = c.text.computeLuminance() > c.well.face.computeLuminance()
        ? c.text
        : c.well.face;
    final inks = {
      'k': line,
      'l': ramp.light,
      'f': ramp.face,
      's': ramp.shade,
      'w': eyes,
      'e': line,
      'a': beak.face,
      'b': beak.shade,
    };
    return PixelPaint(
      size: (math.max(art, drawn), math.max(art, drawn)),
      painter: (canvas) {
        final at = (canvas.width - drawn) ~/ 2;
        for (final (y, row) in sizes[drawn]!.indexed) {
          for (var x = 0; x < row.length; x++) {
            final ink = inks[row[x]];
            if (ink == null) continue;
            canvas
              ..rect(at + x, at + y, 1, 1, ink)
              ..rect(at + drawn - 1 - x, at + y, 1, 1, ink);
          }
        }
      },
    );
  }
}
