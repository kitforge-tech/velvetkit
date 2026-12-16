# frozen_string_literal: true

class UI::CodeBlockPreview < ViewComponent::Preview
  # @label Playground
  # @param title text
  # @param wrap toggle
  def playground(title: "Terminal", wrap: false)
    render(UI::CodeBlock.new(class: "max-w-xl")) do
      safe_join([
        render(UI::CodeBlock::Header.new) do
          safe_join([
            render(UI::CodeBlock::Title.new) { title },
            render(UI::CodeBlock::Actions.new) { render(UI::CodeBlock::CopyButton.new) }
          ])
        end,
        render(UI::CodeBlock::Content.new(wrap: wrap.to_s == "true")) { "bin/rails server -p 3100" }
      ])
    end
  end

  # @label Terminal
  def terminal; render_with_template; end

  # @label File
  def file; render_with_template; end

  # @label Highlighted
  def highlighted; render_with_template; end

  # @label Long lines
  def long_lines; render_with_template; end
end
