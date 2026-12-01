module Helio
  module DashboardHelper
    # The pages the search box offers.
    def nav_items
      [
        { text: "Overview", icon: "layout-dashboard", href: root_path },
        { text: "Customers", icon: "users", href: customers_path }
      ]
    end

    # The rail: Overview, a page of its own, and Customers, a section whose
    # panel lists its pages. { text:, icon:, href: } or { text:, icon:, section:, groups: }.
    def rail_items
      [
        { text: "Overview", icon: "layout-dashboard", href: root_path },
        { text: "Customers", icon: "users", section: "customers", groups: customers_groups }
      ]
    end

    # The section the page being shown is in, whose panel is open; none on the overview.
    def current_section = ("customers" if controller_name.in?(%w[customers notes]))

    # A link to the customers list with some of its filters changed, keeping
    # the rest, and back to the first page.
    def customers_link(**changes)
      current = params.permit(:view, :q, :plan, :sort, :dir).to_h.symbolize_keys
      current.delete(:plan) if current[:plan] == "all"
      customers_path(current.merge(changes).compact_blank)
    end

    # A column header's link: sorts by it, or flips it if it's sorted already.
    def sort_href(column)
      dir = @sort == column && @dir == "desc" ? "asc" : "desc"
      dir = "asc" if @sort != column && column == "company"
      customers_link(sort: column, dir:)
    end

    def sorted(column) = (@dir.to_sym if @sort == column)

    def last_active(date)
      days = (Customer::TODAY - date).to_i
      return "Today" if days.zero?
      return "Yesterday" if days == 1
      return "#{days} days ago" if days < 30

      date.strftime("%-d %b %Y")
    end

    def money(amount) = number_to_currency(amount, precision: 0)

    # "+12.4%" and whether that's good news, for a tile's change badge.
    def change(value, before, lower_is_better: false)
      return [ "New", true ] if before.zero? && value.positive?
      return [ "0%", true ] if before.zero?

      percent = (value - before) * 100.0 / before
      [ "#{'+' if percent.positive?}#{number_with_precision(percent, precision: 1)}%", lower_is_better ? percent <= 0 : percent >= 0 ]
    end

    STATUS_BADGES = { "active" => :success, "trialing" => :secondary, "past_due" => :warning, "cancelled" => :outline }.freeze

    def status_badge(status)
      render(UI::Badge.new(variant: STATUS_BADGES.fetch(status, :outline), class: "rounded-full")) { status.humanize }
    end

    private

    # Every customer, the saved views with their counts, and the five who pay most.
    def customers_groups
      everyone = workspace.customers
      list = controller_name == "customers" && action_name == "index"
      icons = { "active" => "circle-check", "trialing" => "hourglass", "past_due" => "circle-alert", "cancelled" => "ban" }
      views = CustomersController::VIEWS.except("all").map do |view, label|
        { text: label, icon: icons.fetch(view), href: customers_path(view:), count: everyone.count { |c| c.status == view },
          active: list && params[:view] == view }
      end
      top = everyone.sort_by { |c| -c.mrr }.first(5).map do |customer|
        { text: customer.company, icon: "building-2", href: customer_path(customer),
          active: controller_name == "customers" && action_name == "show" && params[:id].to_s == customer.id.to_s }
      end
      [
        [ nil, [ { text: "All customers", icon: "users", href: customers_path, count: everyone.size,
                   active: list && !CustomersController::VIEWS.except("all").key?(params[:view]) } ] ],
        [ "Views", views ],
        [ "Top accounts", top ]
      ]
    end
  end
end
