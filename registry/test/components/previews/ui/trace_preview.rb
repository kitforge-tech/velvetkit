# frozen_string_literal: true

class UI::TracePreview < ViewComponent::Preview
  # @label Playground
  # @param status select { choices: [none, running, error, pending] }
  # @param title text
  # @param description text
  def playground(status: :running, title: "Checking consent forms", description: "")
    status = status.to_s == "none" ? nil : status.to_sym
    render(UI::Trace.new) do
      render(UI::Trace::Line.new(status: status)) do
        safe_join([
          render(UI::Trace::Icon.new(name: "search")),
          render(UI::Trace::Title.new) { title },
          (render(UI::Trace::Description.new) { description } if description.present?)
        ].compact)
      end
    end
  end

  # @label Single Line
  def single_line; render_with_template; end

  # @label Status
  def status; render_with_template; end

  # @label Description
  def description; render_with_template; end

  # @label Collapsible
  def collapsible; render_with_template; end

  # @label Link
  def link; render_with_template; end

  # @label Group
  def group; render_with_template; end
end
