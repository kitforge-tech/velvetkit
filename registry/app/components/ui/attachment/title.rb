# frozen_string_literal: true

# The file name. It truncates, and shimmers while the attachment uploads or
# processes; the shimmer stops for a reader who prefers reduced motion.
class UI::Attachment::Title < UI::Base
  SHIMMER = %w[uploading processing].map do |state|
    p = "group-data-[state=#{state}]/attachment:"
    "#{p}bg-clip-text #{p}text-transparent #{p}bg-[length:200%_100%] " \
      "#{p}bg-[linear-gradient(110deg,var(--muted-foreground)_35%,var(--foreground)_50%,var(--muted-foreground)_65%)] " \
      "#{p}animate-[velvetkit-shimmer_2s_linear_infinite] #{p}motion-reduce:animate-none " \
      "#{p}motion-reduce:bg-none #{p}motion-reduce:text-muted-foreground"
  end.join(" ").freeze

  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.span(content, **@html_attrs, class: cn("truncate text-sm font-medium", SHIMMER, @user_class),
                      data: { slot: "attachment-title", **(@html_attrs[:data] || {}) })
  end
end
