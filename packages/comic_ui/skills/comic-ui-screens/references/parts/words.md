# Words

## `ComicSpeech`

A person and what they say.

`ComicSpeech(…)`

- `required ComicPerson person`: The person associated with this content.
- `String? text`: The text displayed in this composition.
- `String? author`: The attribution printed with the text.
- `bool fill = false`: The balloon takes the row, not just its text's width.
- `Widget? child`: Content placed inside this widget.
- `int? rating`: Stars out of five, for a review: `author`, the stars and `when` then stand over the text.
- `String? when`: The date or time label of the event.

## `ComicBalloon`

A balloon alone.

`ComicBalloon(words, …)`

- `Widget? words`: The text displayed in this composition.
- `Widget? by`: The attribution printed with the text.
- `ComicTail tail = ComicTail.bottomStart`: The edge and direction of the speech tail.
- `double? tailAt`: The fractional position of the tail along its edge.
- `bool? reserveTailSpace`: Reserves layout space for the balloon's tail.
- `bool fill = false`: Whether or how the component fills its available space.
- `bool small = false`: Uses the smaller visual treatment.
- `ComicBalloonForm? form`: The body's form: a rounded box (Comic's own), an oval, a thought's cloud or a shout's points.
- `Widget? child`: Other things to say than words: stars over a line, say.

## `ComicCaption`

The narrator's box.

`ComicCaption(words, …)`

- `Widget words`: The text displayed in this composition.
- `Widget? icon`: The optional glyph beside the text.
- `ComicSpeaker tone = ComicSpeaker.narrator`: The semantic or surface tone of this component.
- `bool free = false`: Draws the caption as a standalone framed label.
- `bool tight = false`: Uses reduced spacing for the compact label.
- `double? textStart`: How far in from the caption's start edge its text begins.

## `ComicBurst`

A figure that shouts.

`ComicBurst(…)`

- `required String number`: The number printed in the figure.
- `String? over`: The text above the main figure.
- `String? under`: The text below the main figure.
- `bool large = false`: A splash's size: 142 by 122 on a phone, 262 by 216 on a desktop.
- `double? width`: The allocated width in logical pixels.
- `double? height`: The allocated height in logical pixels.
- `double? wordSize`: The supporting word size in logical pixels.
- `double? numberSize`: The main numeral size in logical pixels.
- `double tilt = -8`: The drawing's rotation in degrees.
- `int seed = 3`: Moves the jags.
- `int points = 14`: How many points the star has.
- `double spikiness = .28`: How deep its jags cut, as a share of its radius: 0 a round stamp, .28 Comic's own, .6 a spiky shout.

## `ComicPerson`

A person's picture or letters in a ring.

`ComicPerson(…)`

- `String? initials`: Letters shown when no portrait is supplied.
- `Widget? portrait`: An optional caller-supplied portrait widget.
- `ImageProvider<Object>? image`: The person's picture, such as an `AssetImage` or a `NetworkImage`; their initials show until it loads, and if it never does.
- `bool isCurrentUser = false`: Marks content that belongs to the current viewer.
- `bool out = false`: Marks a person as unavailable with a dashed ring.
- `double size = 36`: Its size at the reader's usual text size, in logical pixels; `sizeIn` is the size it draws.
- `String? semanticLabel`: The person's name, for a screen reader; the ring draws only their picture or initials.
- `int fillIndex = 0`: With initials: which of three fills (lamp, shade's tint, you).

`ComicPerson.seeded(…)`: Uses the first letters of the name as a monogram. Also takes `String name`. Without `initials`, `portrait`, `image`, `semanticLabel`, `fillIndex`.

## Its pieces

`ComicBalloonForm`: `rounded`, `oval`, `cloud`, `jagged`

`ComicSpeaker`: `narrator`, `fact`, `currentUser`, `group`, `plain`

`ComicTail`: `bottomStart`, `bottomEnd`, `side`, `top`, `none`
