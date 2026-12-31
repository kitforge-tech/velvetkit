# frozen_string_literal: true

# One sentence on one line, such as "Read the volunteer list". It is the line's
# accessible name, so write the sentence and not just the name of the list. It truncates,
# and shimmers while its line is running; the shimmer stops for a reader who
# prefers reduced motion, and the title still says what is happening.
class UI::Trace::Title < UI::Base
  SHIMMER = "group-data-[status=running]/trace-line:bg-clip-text group-data-[status=running]/trace-line:text-transparent " \
            "group-data-[status=running]/trace-line:bg-[length:200%_100%] " \
            "group-data-[status=running]/trace-line:bg-[linear-gradient(110deg,var(--muted-foreground)_35%,var(--foreground)_50%,var(--muted-foreground)_65%)] " \
            "group-data-[status=running]/trace-line:animate-[velvetkit-shimmer_2s_linear_infinite] " \
            "group-data-[status=running]/trace-line:motion-reduce:animate-none " \
            "group-data-[status=running]/trace-line:motion-reduce:bg-none " \
            "group-data-[status=running]/trace-line:motion-reduce:text-muted-foreground"

  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("min-w-0 truncate", SHIMMER, @user_class),
      data: { slot: "trace-title", **(@html_attrs[:data] || {}) } }
  end
end
