module RegistrationHelper

  def not_yearly_package
    !(params[:time] == 'year' && params[:pre] == '99.99')
  end

  def registeration_headline
    if @amount.blank?
      " Easily embed AR into your projects with your free plan today."
    else
      " Easily embed AR into your projects with your 15 days trial today."
    end
  end

  def plan_time_description
    if @amount.blank?
      "Only pay for experience views"
    else
      "Cancel any time before your trial period ends"
    end
  end

  def plan_fee_description
    if @amount.blank?
      "Free for life. No monthly subscription fee"
    else
      "No commitment, hassle free easy cancellation"
    end
  end

  def button_text(amount, time)
    if not_yearly_package
      "After trial pay $#{amount}/#{time}"
    else
      "Pay $#{amount}/#{time}"
    end
  end
end
