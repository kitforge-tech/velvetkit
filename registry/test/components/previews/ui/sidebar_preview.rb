# frozen_string_literal: true

class UI::SidebarPreview < ViewComponent::Preview
  # @label Default
  def default; render_with_template; end

  # @label With Groups
  def with_groups; render_with_template; end

  # @label With Dropdown Header
  def with_dropdown_header; render_with_template; end

  # @label Collapsible
  def collapsible; render_with_template; end

  # @label Pill Links, Sub-menus and a Storage Meter
  def pill_links; render_with_template; end

  # The sections the full-width-header previews show, each with the pages
  # listed beside the rail when it's open.
  SECTIONS = {
    "home" => { icon: "home", text: "Home",
                pages: [ [ "layout-dashboard", "Dashboard" ], [ "list", "Activity" ], [ "calendar", "Calendar" ] ] },
    "projects" => { icon: "folder-kanban", text: "Projects",
                    pages: [ [ "folder", "All projects" ], [ "star", "Starred" ], [ "package", "Archived" ] ] },
    "inbox" => { icon: "inbox", text: "Inbox",
                 pages: [ [ "mail", "Unread" ], [ "message-circle", "Mentions" ], [ "check", "Done" ] ] },
    "reports" => { icon: "bar-chart-3", text: "Reports",
                   pages: [ [ "chart-column", "Revenue" ], [ "globe", "Traffic" ], [ "download", "Exports" ] ] },
    "team" => { icon: "users", text: "Team",
                pages: [ [ "users", "Members" ], [ "user-plus", "Invites" ], [ "shield", "Roles" ] ] },
    "settings" => { icon: "settings", text: "Settings",
                    pages: [ [ "settings", "General" ], [ "credit-card", "Billing" ], [ "lock", "Security" ] ] }
  }.freeze

  # @label Header Across the Top
  def site_header; render_with_template; end

  # @label Icon Rail and Nested Sidebar
  def icon_rail; render_with_template; end
end
