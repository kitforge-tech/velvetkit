# frozen_string_literal: true

class UI::ItemPreview < ViewComponent::Preview
  # @label Playground
  # @param variant select { choices: [default, outline, muted] }
  # @param size select { choices: [default, sm, xs] }
  # @param title text
  # @param description text
  def playground(variant: :outline, size: :default, title: "Domain", description: "Where your site is served from.")
    render(UI::Item.new(variant: variant.to_sym, size: size.to_sym, class: "max-w-md")) do
      safe_join([
        render(UI::Item::Media.new(variant: :icon)) { render(UI::Icon.new(name: "globe")) },
        render(UI::Item::Content.new) do
          safe_join([ render(UI::Item::Title.new) { title }, render(UI::Item::Description.new) { description } ])
        end,
        render(UI::Item::Actions.new) { render(UI::Button.new(size: :sm, variant: :outline)) { "Edit" } }
      ])
    end
  end

  # @label Variants
  def variants; render_with_template; end

  # @label Sizes
  def sizes; render_with_template; end

  # @label Icon
  def icon; render_with_template; end

  # @label Avatar
  def avatar; render_with_template; end

  # @label Group
  def group; render_with_template; end

  # @label Header and Footer
  def header_and_footer; render_with_template; end

  # @label Link
  def link; render_with_template; end

  # @label Confirmation
  def confirmation; render_with_template; end
end
