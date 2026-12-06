# frozen_string_literal: true

# The area that answers a right-click. It is a wrapper, so it can hold anything:
# a row, a photo, a whole table.
class UI::ContextMenu::Trigger < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def set_context_menu_context(context_menu)
    @context_menu = context_menu
    @id = @html_attrs[:id] || "ui-context-menu-trigger-#{context_menu.id}"
  end

  def html_options
    opts = @html_attrs.dup
    opts[:id] = @id
    opts[:class] = cn("[-webkit-touch-callout:none]", @user_class)
    opts[:tabindex] = 0 if @context_menu.focusable?
    opts[:"aria-haspopup"] = "menu" if @context_menu.focusable?
    data = opts[:data] || {}
    # Long press on touch, and the right-click itself.
    actions = %w[contextmenu->ui--context-menu#contextmenu pointerdown->ui--context-menu#pressStart
                 pointermove->ui--context-menu#pressMove pointerup->ui--context-menu#pressEnd
                 pointercancel->ui--context-menu#pressEnd]
    opts[:data] = data.except(:action).merge("ui--context-menu-target": "trigger",
                                             action: [ *actions, data[:action] ].compact.join(" "))
    opts
  end
end
