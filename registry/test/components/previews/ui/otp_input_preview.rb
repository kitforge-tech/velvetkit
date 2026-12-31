# frozen_string_literal: true

class UI::OtpInputPreview < ViewComponent::Preview
  # @label Playground
  # @param length number { min: 1, max: 8 }
  # @param type select { choices: [numeric, alphanumeric] }
  # @param size select { choices: [sm, default, lg] }
  # @param label text
  # @param hint text
  # @param grouped toggle
  # @param disabled toggle
  # @param error text
  def playground(length: 6, type: :numeric, size: :default, label: "Verification code", hint: "", grouped: false,
                 disabled: false, error: "")
    length = (length.presence || 6).to_i.clamp(1, 8)
    groups = grouped && length > 1 ? [ length / 2, length - length / 2 ] : nil
    render(UI::OtpInput.new(name: "code", length: length, type: type.to_sym, size: size.to_sym, groups: groups,
                            label: label.presence, hint: hint.presence, disabled: disabled, error: error.presence))
  end

  # @label Sizes
  def sizes; render_with_template; end

  # @label Verify Sign In
  def verify_sign_in; render_with_template; end

  # @label Grouped Code
  def grouped; render_with_template; end

  # @label States
  def states; render_with_template; end
end
