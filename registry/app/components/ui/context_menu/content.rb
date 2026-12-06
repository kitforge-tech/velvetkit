# frozen_string_literal: true

# The menu itself: the dropdown menu's content and items, placed at the pointer
# and driven by the context menu's controller. It takes the same `with_item`,
# `with_label` and `with_divider` as UI::Menu::Content.
class UI::ContextMenu::Content < UI::Menu::Content
  def initialize(class: nil, **html_attrs)
    super(side: :bottom, align: :start, class: binding.local_variable_get(:class), **html_attrs)
  end

  def set_context_menu_context(context_menu)
    @context_menu = context_menu
    @id = @html_attrs[:id] || "ui-context-menu-content-#{context_menu.id}"
  end

  # The dropdown's controller isn't here, so its target and the trigger it
  # points at go. Keys are heard on the menu, not on a trigger.
  def html_options
    opts = super.except(:"data-ui--menu-target", :"data-side", :"data-align")
    # The menu takes focus when a pointer opens it, so arrow keys work; the
    # items show their own ring, so the menu needn't.
    opts[:class] = cn(opts[:class], "outline-none")
    opts[:"data-ui--context-menu-target"] = "content"
    opts[:"data-slot"] = "context-menu-content"
    opts[:"aria-label"] ||= t("ui.context_menu.label", default: "Actions")
    opts[:"data-action"] = "keydown->ui--context-menu#keydown click->ui--context-menu#pick"
    opts
  end
end
