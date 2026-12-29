# Colours, text styles, distances, icons

`theme` is `CivicTheme.of(context)`.

## `CivicTextTheme`: `context.civicText.bodySmall`

- `headingXL`: A page's question or its one title.
- `headingL`: A page's title where it is not the question; a confirmation's title.
- `headingM`: A section of a page.
- `headingS`: A group inside a section; a row's title.
- `body`: What people read.
- `bodySmall`: What supports it: a row's second line, small print.
- `label`: Bold words that name what follows: a key in an answers summary, an error message, the answer chosen in an open list.
- `caption`: A hint, a step count over a heading.
- `button`: A button's words.
- `code`: A reference number or a code: every character told apart.
- `capHeight`: The surface's capitals as a share of its size, which centres words in a box (`RawCapCenter`).

## `CivicSpacing`: `CivicSpacing.s24`

- `s2`: 2 pt: a hairline's clearance inside a part: a count clear of its disc, a scroll thumb clear of its track, the seam between two joined surfaces.
- `s4`: 4 pt: between a label's two lines of words, inside a tag.
- `s8`: 8 pt: a label to its hint, a hint to its field.
- `s12`: 12 pt: between the rows of a list of choices.
- `s16`: 16 pt: inside a band; between paragraphs.
- `s20`: 20 pt: the phone's page margin.
- `s24`: 24 pt: between the fields of a form.
- `s32`: 32 pt: before an action; the tablet's page margin.
- `s40`: 40 pt: the desktop's page margin.
- `s48`: 48 pt: between the sections of a page.
- `s64`: 64 pt: before the end of a page.

## `CivicTone`: `CivicTone.success`

- `neutral`: Nothing to report: not started, closed, a draft.
- `info`: Something is happening: in progress, received, under review.
- `success`: Done and well: completed, approved, paid.
- `warning`: Look at this: action needed, due soon, expiring.
- `error`: Something went wrong: rejected, overdue, failed.
