# frozen_string_literal: true

# The check a component makes on an address before it draws a link. The address
# may come from a person or a model, so only a web address (http or https), a
# mailto address, a path in the app and a # anchor are links. Anything else is
# not, and the component draws its content without one.
#
# It is a file of its own, so `velvetkit:add` brings it to an app that has
# changed its copy of UI::Base.
module UI::Base::SafeHref
  SCHEMES = %w[http https mailto].freeze

  # The address, or nil when it should not be a link.
  def safe_href(url)
    # A browser ignores these characters, so read the address without them.
    href = url.to_s.scrub("").delete("\t\r\n").gsub(/\A[\u0000-\u0020]+|[\u0000-\u0020]+\z/, "")
    return if href.empty? || href.match?(%r{\A[/\\]{2}})

    scheme = href[/\A([a-z][a-z0-9+.-]*):/i, 1]
    href if scheme.nil? || SCHEMES.include?(scheme.downcase)
  end
end
