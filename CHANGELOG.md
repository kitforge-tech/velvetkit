# Changelog

## Unreleased

Changes:

- Fix: `MoneyInput`: an amount too large to show, with more than 30 digits
  before its decimal point, is now ignored and leaves the field empty. So is a
  value that isn't a number. The field takes up to 30 digits as well, where it
  kept the first 15: typing or pasting more leaves the amount as it was.
- Fix: `MoneyInput`: where the comma is the decimal mark, a posted amount given
  back as text, "1234.56", is read as 1.234,56. Before, it was read as
  123.456,00. Text in the locale's format, "1.234,56", is read as before.
- Fix: `MoneyInput`: always posts all its decimals. Before, "1234.5" and Enter
  posted "1234.5"; now it posts "1234.50", as leaving the field first does.
- Fix: `Chart`: a value that large, or one that isn't a finite number, is a
  gap, as `nil` is. In a pie, the other slices share the whole.
- Fix: `Progress`: against a `max:` that large, the bar shows no amount, and a
  `value:` that large fills it. A segment that large, or one that isn't a
  number, shows "—" and adds nothing. None of them is an error.
- Fix: `Rating`: a `count:` that large isn't shown, and a score that isn't a
  number is no score.
- Fix: `DatePicker`: long text that isn't a date is shown as given, as short
  text is.
- `Kbd`: looks for a modifier once in each shortcut. It looks the same.

Upgrading an app: the generator copies these files into the app, so updating
the gem alone doesn't change them. Update the gem, then run `bin/rails generate
velvetkit:add money_input chart progress rating date_picker kbd --force` to get
the fixes. Name only the components the app has: the command adds any it
doesn't, with what they use, such as `chart.js` for `chart`.

`--force` replaces the app's copies, and those of the components they use,
without asking. Without it, the generator asks about each file that differs
from the new version, whether or not you changed it. Either way, if the app has
`docs/velvetkit.md`, it writes that and `.claude/skills/velvetkit/SKILL.md`
again without asking.

A stored amount of more than 30 digits shows as an empty `MoneyInput`, and
saving that form clears it. If an app with a decimal comma changes a posted
amount to the locale's format before giving it back as text, it no longer needs
to.

New components:

- `Attachment`: a file attached to a message, with its icon or picture, name,
  upload state and buttons.
- `Bubble`: the surface of a chat message, in solid, quiet or bare styles, with
  reactions and grouping.
- `CodeBlock`: a block of code with a title and a copy button.
- `InlineCitation`: a source in the middle of a sentence, shown as a small chip
  that opens a card with its title and description.
- `Item`: a row with an icon or picture, a title and description, and actions,
  for lists of things.
- `Marker`: one muted line for something the system did, such as a status, a
  note or a date between messages.
- `Message`: one turn in a chat, the person's message or the agent's reply with
  its actions underneath.
- `MessageScroller`: a scrolling list of messages that follows the newest one
  while a reply streams and stops when the reader scrolls up.
- `PromptInput`: the box where a person types a message to an agent, with a
  text box that grows, a row of tools and a send button that becomes Stop. The
  text stays while the same form stays on the page; the notes show how to keep it.
- `Suggestion`: a short prompt shown as a button, that a person sends in one
  click.
- `Trace`: the steps an agent takes in a turn, each a line that is running,
  done or failed, and can open for detail.

Changes:

- Recipe: Confirmation, an `Item` with two buttons that asks before the agent
  acts, with what to show after each answer.
- Recipe: Questionnaire, a `RadioGroup` in a form for a question with a set of
  answers.
- Recipe: Context Chip, a `Badge` with a remove button for what the assistant
  can see.
- Recipe: Agent Picker, a `Menu` to choose an agent by its name and what it
  does.
- Recipe: Inline Action, a `Button` on content that shows the result under it.
- `HoverCard`: no space after it, so a full stop can follow.
- Docs: a guide to the AI components, with how to treat text from a model and how
  to keep the text in a `PromptInput`.

To add the AI components, run `bin/rails generate velvetkit:add attachment
bubble code_block inline_citation item marker message message_scroller
prompt_input suggestion trace`. The recipes also use `radio_group badge menu
button`.

Upgrading an app: `Trace`, `Marker` and `Attachment` shimmer while something is
in progress, with the `velvetkit-shimmer` keyframes. A new app gets them with
`velvetkit.css`; an app that already has its own copy of that file needs to
copy them from the new one.

## 0.6.3 — 2026-12-13

New components:

- `Calendar`: a month calendar shown in the page, to pick a date or a range,
  on Vanilla Calendar Pro.
- `ContextMenu`: a menu that opens at the pointer on right-click or a long
  press, with the same items as the dropdown menu.
- `HoverCard`: a card of extra detail that opens when you hover or focus a
  link, and stays open while the pointer is on it.
- `OtpInput`: a one-time code field, one box for each character, that takes a
  paste or an SMS autofill and can submit when it is full.
- `ScrollArea`: a scrollable box with a slim themed scrollbar, vertical,
  horizontal or both, that keyboard users can reach.
- `Sortable`: a list, row or grid of cards that can be put in order by
  dragging, by touch or with the keys.

Changes:

- `Table`: cells to edit (text, number, select or date), saved together or one
  by one with autosave. (#133)
- `Table`: columns to resize, fit, hide and reorder, and a first column that
  stays put. (#133)
- `Table`: rows dragged into order and saved to a position, rows that expand,
  stacked rows on a phone, and compact, striped and loading looks. (#133)
- `Menu`: arrow keys, Home, End and Tab move through an open menu, and picking
  an item closes it. (#133)
- Fix: `SelectionBar`: Escape closes an open menu or popover in the list
  before it clears the selection. (#133)
- `Toast`: no border on any variant. (#131)
- Docs: component pages are wider on large screens. (#133)

Upgrading an app: re-run `velvetkit:add table menu select date_picker
selection_bar toast` for these changes. `table` now also adds `Sortable`,
`Select`, `DatePicker` (with its calendar package) and the other components its
new features use.

## 0.6.2 — 2026-12-01

Changes:

- `Sidebar`: a rail with no panel showing is the whole sidebar, like any
  other: open, its buttons show their names beside the icons, and the
  trigger collapses it to the icons. Before, the sidebar kept its full width
  with an empty space beside the rail. The motion is smoother too: the rail,
  its buttons and the panel move with the sidebar's width, a panel slides
  out clipped and fades when the sidebar collapses, and fades in when a rail
  button shows it. A rail link to a page with no panel slides the panel out
  before the page loads, so the change is seen, not jumped to. (#117)
- Docs: Helio, the example dashboard, fills the window with the rail layout:
  a header across the top, an icon rail, and a panel of Customers' views.
  (#117)

## 0.6.1 — 2026-11-30

Changes:

- `Sidebar`: two more layouts. A `header` on `Sidebar::Wrapper` stretches
  across the top, on the sidebar's surface so the two frame the page, with
  the sidebar and page below it; the sidebar sticks just under the header,
  as tall as what's left, with no height to work out by hand
  (`header_height:`, 3.5rem by default). And an icon rail with a panel of
  pages beside it, both `nested:` sidebars inside the outer one, which
  collapses to the rail and opens both as the phone's drawer. A rail button
  with `section:` shows that section's panel straight away, with no page to
  load, and opens the sidebar if it was collapsed. `MenuButton` has
  `shape: :block`, a row whose current page is filled in as a rounded block
  with no bar at the edge; `shape: :icon` for the rail, a square filled in
  for the current section with its name as a tooltip; and `tooltip:` for any
  shape. `Wrapper` takes `sidebar_width:` and keeps a `style:` of its own.
  (#115)
- `Tooltip`: positioned `fixed`, so one inside a clipped box, such as a
  sidebar, shows in full beside it. (#115)

## 0.6.0 — 2026-11-23

New components:

- `FileTree`: folders and files in a tree that opens and closes, with arrow
  keys to move through it.
- `Rating`: a score in stars, shown to the half star with its count, or chosen
  with a radio for each star. A star grows under the pointer and pops when
  chosen with the arrow keys; `show_value: true` shows the chosen score
  beside a field, as "4/5", and `thanks: true` swaps the field's error for
  "Thank you for your rating" once a score is chosen.

Changes:

- `Carousel`: indicators, with `indicators: true`: a dot for each place the
  strip stops, the lit one following the scroll as you swipe, and a tap on
  one scrolling to its card. They're off by default. (#102)
- Docs: the Image page's Radii and Sizing examples draw a photo that fills
  its frame, so each radius and each width reads differently, and Radii adds
  `xs`. (#105)
- Docs site: runs on Ruby 3.4.13, with `net-ssh` and `puma` updated, to clear
  security advisories. (#103)

## 0.5.1 — 2026-11-15

Changes:

- Fix: the focus ring shows on click again, as well as on Tab. 0.5.0 moved
  it to `:focus-visible`, so a click on a button, link, tab, menu item,
  checkbox, radio, switch, sidebar link or gallery button drew no ring. (#95)
- Docs: an Upgrading guide at /docs/upgrading takes an app from 0.4 to 0.5
  in one place: one `velvetkit:add` for every changed component, and the
  sidebar's `collapsible:` and `state:` with before and after code. (#98)
- Docs: every guide and chart page is also Markdown, at the same address
  with `.md`, and llms.txt links them. The upgrading guide and the release
  notes can be copied as Markdown or opened in Claude or ChatGPT, and
  llms-full.txt ends with both. (#100)

Upgrading an app: re-run `velvetkit:add` for `base`, `button`, `link`,
`badge`, `tabs`, `accordion`, `menu`, `checkbox`, `radio_group`, `switch`,
`sidebar` and `gallery`.

## 0.5.0 — 2026-11-15

New components:

- `Carousel`: a row of cards that swipes and scrolls sideways, each stopping
  at the edge, with previous and next buttons that show only while there's
  more to see that way.
- `SelectionBar`: "3 selected", a button to clear them and the actions for
  all of them at once, over a table with `selection:` or any list whose
  boxes it can count. It keeps "select all" in step, Shift-click chooses a
  run, and Escape clears. An "all" box inside a `data-selection-group`
  chooses just that group, such as a day's photos.
- `Scrubber`: a rail down the side of a long list for jumping through it by
  date, with years marked, the date under the pointer, dragging like a
  scrollbar, and one tab stop whose arrow keys move between the marks.
- `Fieldset`: a group of controls under one legend, with a hint and an error
  message for the group.

Changes:

- `RadioGroup` and `ToggleGroup` take `legend:`, `hint:` and `error:`,
  through the new `Fieldset`. (#87)
- `Sidebar` is a drawer on phones, opened by the same trigger, with a
  backdrop, Escape, and focus moved in and back. It sticks to the top and
  fits the wrapper's height, so a bar above the app no longer pushes its
  footer out of sight. Menu items take a sub-menu (`with_sub_menu`), opened
  from an arrow beside the link and open when one of its links is the
  current page, and `with_menu_button` takes `shape: :pill`. `collapsible:`
  now says what the trigger does (:icon, :offcanvas or :none) and `state:`
  whether it starts collapsed; left out, it's what the reader last chose,
  kept in a cookie so the page is drawn that way from the start.
- `Table`: headers sort with `sort_href:` and `sorted:` (and say so to
  screen readers), `selection:` adds a checkbox to each row and one for
  all, and `sticky_header: true` with `max_height:` keeps the header in sight.
- `Gallery`: `strip: false` leaves the page to show the images its own
  way, such as a grid of photos, and `gallery.trigger(index)` opens any of
  them in the overlay. In the overlay, `image.with_info` shows in a panel
  beside the image and `image.with_action` adds a button to the top bar.
- `Chart`: `precision:` sets the decimals (0 for whole dollars), and
  `show_data: false` leaves the table of numbers to screen readers. A pie
  or donut sits beside its legend by its own width, not the window's, so it
  fits a narrow card.
- `Checkbox` shows a dash when it's partly checked (`indeterminate`).
- Buttons, links, tabs, menu items, checkboxes, radios and switches show
  their focus ring for the keyboard only (`:focus-visible`), not after a
  mouse click. Text fields keep theirs on click.
- Docs: two more examples. Helio, a dashboard at /examples/dashboard, is the
  admin side of a software company: customers to search, filter, sort,
  choose and act on in bulk, a page for each with its invoices, activity
  and notes, and an overview whose numbers change with the period. Pinhole,
  a photo library at /examples/photos, has highlights, photos by day, a date
  scrubber, albums, an archive and a bin, and a viewer with an info panel.
- Docs: an Examples page, linked from the header, shows apps built with
  VelvetKit. The first, Daily Goods, is a shop you can use at
  /examples/store: a front page with categories, reviews and a newsletter
  signup, filters (price, rating, colour, features) and sorting, a cart, and
  a page for each product with photos, details and reviews, all without a
  page reload. A sign-in flow is on the way.
- Fix: a collapsed `inset` or `floating` sidebar is wide enough for its
  icons; they were clipped by the panel's padding.
- Fix: a class given to `Sidebar::Inset` replaces the one it clashes with
  (`bg-transparent` for its background, `shadow-none` for its shadow). Both
  used to land on the element and the inset's own often won.
- Fix: `Select` puts `aria-label` and `aria-labelledby` on its visible button.
  They went on the hidden native select, which left the dropdown with no name
  for screen readers. (#80)

Upgrading an app: re-run `velvetkit:add` for `sidebar`, `table`, `gallery`,
`chart` and `checkbox`. A sidebar that passed `collapsible: :icon` to start
collapsed now passes `state: :collapsed`; `collapsible: :none` now means it
can't collapse. The choice is kept in a cookie, not `localStorage`. The
sidebar is no longer `position: fixed`, so a `transform` added to keep it
inside a box can go; give the wrapper a height instead
(`class: "h-[calc(100svh-3rem)]"`). Phones get the drawer, so a sheet that
stood in for it can go too.

Upgrading an app: `RadioGroup` and `ToggleGroup` now render through the new
`Fieldset`, so re-run `velvetkit:add radio_group toggle_group` to get it with
them. Without `legend:`, `hint:` or `error:` they render as before.

## 0.4.2 — 2026-11-09

Changes:

- `Card` is redesigned: a soft ring instead of a border and shadow, tighter
  padding, a smaller title, and a tinted footer band. It gains
  `header.with_action` for a button or badge at the top right,
  `card.with_image` for a picture edge to edge across the top, `size: :sm`,
  and `spacing:`. The examples are new.

Upgrading an app: re-run `velvetkit:add card`. Cards now have 16px of padding
where they had 24px; `spacing: 6` gets the old padding back. If you colour a
card's edge with a `border-*` class, use `ring-*` instead, and remove any
`pt-6` added to the first part of a card, which the card now handles. A card
with no parts, just a block, keeps its own padding as before.

## 0.4.1 — 2026-11-09

New components:

- `Slider`: a handle to drag for a value, or two for a range such as a price
  band, with value text, labelled marks and form binding. The knob follows
  the pointer freely and the value keeps to the step.
- `MoneyInput`: an amount of money, grouped as it's typed (1,23,456.78 for
  rupees, 123,456.78 otherwise) with its currency sign, decimals filled in
  when the field is left, and the plain number (123456.78) posted in a
  hidden field. The sign, separators and decimals follow the app's locale.
  ↑ and ↓ step by one unit, or `step:`, and Shift by ten.
- `ScanInput`: a field for barcode and QR scanners. Enter (or Tab) submits
  the form with the code and empties the field, codes scanned while one is
  still being sent wait their turn, and it keeps focus when focus falls to
  the page. A `scan` event lets the page handle codes itself; `capture:`,
  `keyboard: false` and `suffix: :tab` suit scan-only pages and handhelds.

## 0.4.0 — 2026-11-08

New components:

- `Timeline`: dated entries down the page (order status, stock history, an
  activity log), drawn as circles, dots or circles in a colour each.
- `NumberInput`: a number field with - and + buttons that keep counting while
  held; `change` fires once on release, so a cart row submits once.
- `Gallery`: product photos with thumbnails and swiping, opening over the
  page to zoom and pan, or `zoom: :hover` for a lens and a magnified pane.
- `Chart`: line, bar, stacked bar, pie and donut charts on Chart.js, with a
  legend, tooltips, keyboard reading, a table of the numbers, and animation.
  The docs site has a Charts section with a page for each.
- `Progress`: a bar for an upload, an import or storage used, with a value or
  sliding while there's none yet, in tones, and split into coloured segments
  with a legend. Setting its value attribute from JavaScript moves it live.
- `Kbd`: a key or shortcut, shown as each reader's computer labels it (⌘ on a
  Mac, Ctrl on Windows, Super on Linux), with `bind:` to press a button or
  focus a field when the shortcut is pressed.
- `Command`: a search box over pages, actions and records, inline or opened
  with ⌘K, ranking by best match, with groups, shortcuts, and server search
  with `url:`.

Changes:

- `Select` searches the server as you type with `url:` (JSON back), with a
  spinner when it's slow, results remembered for a minute, and choices kept
  when later searches no longer list them.
- `DatePicker` moves from Cally to Vanilla Calendar Pro and takes
  `range: true` for From and To, with presets such as Last 7 days, two months
  side by side, and a hover preview. Typed dates take digits only, the
  separators go in as you type, and the calendar opens on click or focus.
- `FileField` shows a tile for each chosen file, checks `accept:` and
  `max_size:`, and with `direct_upload: true` sends each file to storage
  through Active Storage as it's chosen, with a progress bar. Bound to a
  form, it shows the record's attachments.
- The chart colours, `--chart-1` to `--chart-5`, are now velvet, orange,
  aqua, blue and magenta, checked for colour-blind readers in both themes.
- `velvetkit:add` puts the bundles Chart, Date Picker and Data Grid load on
  demand (`chart_js.ts`, `vanilla_calendar.ts`, `ag_grid.ts`) into the app's
  JavaScript build: `bun.config.js`, `webpack.config.js`, or a build script
  that lists `application.js`. Before, they were copied but never built, so
  those components failed to load their library.
- The docs site's search is the kit's own `Command`.

Upgrading an app: re-run `velvetkit:add` for `date_picker`, `select` and
`file_field`, and copy the new `--chart-*` values into your `velvetkit.css`.
`date_picker` now needs `vanilla-calendar-pro` instead of `cally`, and loads
`app/javascript/vanilla_calendar.ts` as its own entry point; `file_field`
needs `@rails/activestorage`. If you added `chart_js.ts`,
`vanilla_calendar.ts` or `ag_grid.ts` to your build by hand, `add` leaves
it as it is. `progress` needs the `velvetkit-progress` keyframes from the new
`velvetkit.css`; without them a bar with no value doesn't move.

- Fix: Rails 8.1.4.1, for security advisories in Active Storage and Action Pack.
- Fix: the docs site shows a component added to the catalog without a server
  restart.

## 0.3.0 — 2026-11-03

New components:

- `Stepper`: the steps of a multi-step form, done, current or to come, with
  dots, centred labels, panels moved between in the browser, and links back
  to done steps.
- `ConfirmDialog`: a styled dialog that answers `data-turbo-confirm`, so every
  existing confirm uses it.
- `ToggleGroup`: a row of buttons choosing one or several, posting like
  radios or checkboxes.
- `EmptyState`: an icon, title, text and actions for a page with nothing to
  list.

Changes:

- Icons come from Lucide, Tabler or Phosphor, chosen with
  `velvetkit:install --icons=`, and are drawn as inline SVG.

## 0.2.2 — 2026-11-02

Changes:

- Fix: the `plus`, `search`, `ellipsis-vertical` and `grip-vertical` icons were
  missing from installs.

## 0.2.1 — 2026-11-01

New components:

- `NavigationMenu`: site navigation with links and panels of rich links that
  open on hover or click.

## 0.2.0 — 2026-11-01

New components:

- `Toast`: stacked messages that dismiss themselves.
- `SessionTabs`: tabs for open sessions, with a button to add one.
- `Skeleton`: a pulsing placeholder in a piece of content's shape while it
  loads.
- `FileField`: a drag-and-drop file picker with a label, hint and error
  message, standalone or with a form builder.

Changes:

- Fix: `Menu` content positions itself with the fixed strategy, so it isn't
  clipped by a scrolling container.
- Fix: dependencies updated for security advisories in `addressable` and `rack`.

## 0.1.0 — 2026-10-29

New components:

- `FormField`: a label, a control, a hint and an error message in one. The
  form controls take `hint:` and `error:` and wrap themselves in it.
- `Textarea`: a multi-line field that can grow with its text.
- `Collapsible`: a section that opens under its trigger.
- `TableOfContents`: an "On this page" list that highlights the section
  being read.

Changes:

- The docs site has a Building forms guide.
- Fix: `NativeSelect` keeps the model's value when the form is rendered again.
- Fix: `InputGroup` shows its error border, and draws one focus ring at a time.
- Fix: `TableOfContents` doesn't animate its first highlight on page load.

## 0.1.0.beta — 2026-10-26

New components:

- 38 components, with their Stimulus controllers, tests and Lookbook
  previews: `Accordion`, `Alert`, `Avatar`, `AvatarGroup`, `Badge`, `Banner`,
  `Breadcrumb`, `Button`, `ButtonTo`, `Card`, `Checkbox`, `DataGrid`,
  `DatePicker`, `Dialog`, `Divider`, `Icon`, `Image`, `Input`, `InputGroup`,
  `Label`, `Link`, `Menu`, `NativeSelect`, `Pagination`, `PasswordInput`,
  `Popover`, `RadioGroup`, `Select`, `Sheet`, `Sidebar`, `Spinner`, `Switch`,
  `Table`, `Tabs`, `Text`, `ThemeToggle`, `Tooltip` and `Typography`.

Changes:

- First release of the component library.
- `velvetkit:install` and `velvetkit:add` generators, with a configurable namespace.
- `Select` is a styled dropdown (listbox, keyboard, type-ahead), with
  `searchable:` and `multiple:`; it posts through a hidden native select, so
  forms work unchanged. The browser's own control is now `NativeSelect`.
- `velvetkit:add --all`, and support for cssbundling-rails Tailwind entry points.
- Docs site for velvetkit.com in `site/`, built from the registry.
- `velvetkit:ai`, run by `install` and kept current by `add`: `docs/velvetkit.md`,
  a Claude Code skill and an AGENTS.md section, so agents use the kit.
- Primary colour is velvet, `#4D1A7F`, lifted in dark mode to stay readable.
- Fix: `Icon` dropped its icon name when given `data:` attributes.
