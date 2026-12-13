# The server behind Table's editing demo: it checks the changed fields as an app
# would, and answers 204 or 422 with the message for each field it won't take.
# It answers a little slowly on purpose, so the saving state can be seen.
# Nothing is kept.
class DemoTableController < ApplicationController
  # It keeps and changes nothing, so there's nothing for a forged request to
  # do; and the docs pages it's posted from are cached without a session.
  skip_forgery_protection

  IN_STOCK = 100

  DELAY = Rails.env.test? ? 0 : 0.4

  def update
    sleep DELAY
    errors = lines.each_with_object({}) do |(id, fields), found|
      message = quantity_error(fields[:quantity]) if fields.key?(:quantity)
      found["lines[#{id}][quantity]"] = message if message
    end
    return head :no_content if errors.empty?

    render json: { errors: errors }, status: :unprocessable_entity
  end

  # A row was moved. An app would write the positions; nothing is kept here.
  def positions
    sleep DELAY
    known = params[:id].present? && Array(params[:ids]).include?(params[:id])
    head(known ? :no_content : :unprocessable_entity)
  end

  private

  def lines
    params.fetch(:lines, {}).to_unsafe_h.select { |_, fields| fields.is_a?(Hash) }.transform_values(&:with_indifferent_access)
  end

  def quantity_error(value)
    quantity = Integer(value.to_s, 10, exception: false)
    return "Enter a whole number, 1 or more" unless quantity&.positive?

    "Only #{IN_STOCK} in stock" if quantity > IN_STOCK
  end
end
