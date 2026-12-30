# frozen_string_literal: true

# The file name. It truncates, and shimmers while the attachment uploads or
# processes; the shimmer stops for a reader who prefers reduced motion.
class UI::Attachment::Title < UI::Base
  # Written out whole, since Tailwind finds classes by reading this file and
  # can't see ones built from pieces.
  SHIMMER = "group-data-[state=uploading]/attachment:bg-clip-text group-data-[state=uploading]/attachment:text-transparent " \
            "group-data-[state=uploading]/attachment:bg-[length:200%_100%] " \
            "group-data-[state=uploading]/attachment:bg-[linear-gradient(110deg,var(--muted-foreground)_35%,var(--foreground)_50%,var(--muted-foreground)_65%)] " \
            "group-data-[state=uploading]/attachment:animate-[velvetkit-shimmer_2s_linear_infinite] " \
            "group-data-[state=uploading]/attachment:motion-reduce:animate-none " \
            "group-data-[state=uploading]/attachment:motion-reduce:bg-none " \
            "group-data-[state=uploading]/attachment:motion-reduce:text-muted-foreground " \
            "group-data-[state=processing]/attachment:bg-clip-text group-data-[state=processing]/attachment:text-transparent " \
            "group-data-[state=processing]/attachment:bg-[length:200%_100%] " \
            "group-data-[state=processing]/attachment:bg-[linear-gradient(110deg,var(--muted-foreground)_35%,var(--foreground)_50%,var(--muted-foreground)_65%)] " \
            "group-data-[state=processing]/attachment:animate-[velvetkit-shimmer_2s_linear_infinite] " \
            "group-data-[state=processing]/attachment:motion-reduce:animate-none " \
            "group-data-[state=processing]/attachment:motion-reduce:bg-none " \
            "group-data-[state=processing]/attachment:motion-reduce:text-muted-foreground"

  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.span(content, **@html_attrs, class: cn("truncate text-sm font-medium", SHIMMER, @user_class),
                      data: { slot: "attachment-title", **(@html_attrs[:data] || {}) })
  end
end
