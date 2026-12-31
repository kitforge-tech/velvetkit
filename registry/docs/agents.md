# VelvetKit components in this app

This app builds its UI from VelvetKit components: ViewComponents styled with
Tailwind CSS 4 and wired up with Stimulus. They were copied into the app by
the `velvetkit` gem and are now the app's own code, under `UI::`.

Use them for every new screen. Reach for raw HTML and Tailwind only when no
component fits, and never build a second version of a component that exists.

## Where things are

- Components: `app/components/ui/` (`UI::Button` is `app/components/ui/button.rb`)
- Their Stimulus controllers: `app/javascript/controllers/ui/`, registered as `ui--<name>`
- Tests: `test/components/ui/` (Minitest, `render_inline`)
- Lookbook previews: `test/components/previews/ui/`
- Design tokens: `app/assets/tailwind/velvetkit.css`
- Strings: `config/locales/velvetkit.en.yml`, under `ui.`
- Icons: `app/assets/icons/`, one SVG per icon, from the library named in `config/velvetkit.yml`

## Rules

1. **Render, with slots.** Components take keyword arguments and fill their
   parts through `with_*` slots in a block:

   ```erb
   <%= render(UI::Card.new) do |card| %>
     <% card.with_header do |header| %>
       <% header.with_title { "Billing" } %>
     <% end %>
     <% card.with_content { "…" } %>
   <% end %>
   ```

2. **Pass `class:` to adjust, not to restyle.** Your classes are merged with
   the component's by tailwind_merge, and yours win on conflict. For a
   different look, use a `variant:` or `size:` the component already has.

3. **Never hardcode colours.** Use the tokens: `bg-primary`,
   `text-muted-foreground`, `border-input`, `bg-card`, `text-destructive`.
   They switch with dark mode. Hex values and `blue-600` don't.

4. **Need a component the app doesn't have yet?** Add it from the kit rather
   than writing one: `bin/rails generate velvetkit:add <name>`. It copies the
   component with everything it depends on, and refreshes this file.
   Available: {{available}}.

5. **Icons are SVG files** in `app/assets/icons`, named as the app's icon
   library names them (`icons:` in `config/velvetkit.yml`: lucide, tabler or
   phosphor). `UI::Icon.new(name: "calendar")` draws
   `app/assets/icons/calendar.svg`. Before using an icon the app doesn't have
   yet, run `bin/rails generate velvetkit:icons calendar`; one with no file
   draws a dashed square.

6. **User-facing text goes through I18n**, as the components' own strings do.

7. **Changing a component is fine**, it's app code. Keep its test passing, and
   update its Lookbook preview so the change can be seen.

8. **Links that look like buttons** use `UI::Link.new(href:, variant:, button_variant: true)`.
   Without `button_variant: true` a link is styled as text.

## Text from a model

Treat text from a model like text from a visitor: it can repeat words from a
page or a file the app doesn't control. Components escape plain text. When you
show formatted text:

- Turn Markdown into HTML first, then sanitize the HTML. Never the other way round.
- Name the tags to permit, and permit only the `href` attribute, as in the code
  below. A class or a style from the text could cover other parts of the page.
- Remove images from other sites, or permit only named hosts.
- Permit only `http` and `https` links. `UI::Item`, `UI::Marker`,
  `UI::Bubble::Content` and `UI::InlineCitation` check the address they get.
  `sanitize` keeps some other links, such as `mailto:` and `tel:`, so remove
  those yourself.
- Use `html_safe` only for the output of a highlighter that escapes the code,
  such as Rouge in a `UI::CodeBlock::Content`.

```erb
<%# html is what your Markdown library made from the text of the model. %>
<%= sanitize html,
      tags: %w[p br strong em ul ol li blockquote pre code a],
      attributes: %w[href] %>
```

## Components installed here

Each section below lists a component's arguments, slots and working
examples. The examples are the same templates its Lookbook previews render.
