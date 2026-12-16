# frozen_string_literal: true

# The text of a UI::Marker. `shimmer: true` makes it shimmer while something is
# in progress; the shimmer stops for a reader who prefers reduced motion, and
# the text still says what is happening.
class UI::Marker::Content < UI::Base
  SHIMMER = "bg-clip-text text-transparent bg-[length:200%_100%] " \
            "bg-[linear-gradient(110deg,var(--muted-foreground)_35%,var(--foreground)_50%,var(--muted-foreground)_65%)] " \
            "animate-[velvetkit-shimmer_2s_linear_infinite] motion-reduce:animate-none " \
            "motion-reduce:bg-none motion-reduce:text-muted-foreground"

  def initialize(shimmer: false, class: nil, **html_attrs)
    @shimmer    = shimmer
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.span(content, **@html_attrs, class: cn("min-w-0 truncate", (SHIMMER if @shimmer), @user_class),
                                    data: { slot: "marker-content", **(@html_attrs[:data] || {}) })
  end
end
