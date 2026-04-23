class PublicController < ActionController::API
  require 'sendgrid-ruby'
  include SendGrid

  def send_email
    from = SendGrid::Email.new(email: 'myalldevices2021@gmail.com')
    to = SendGrid::Email.new(email: params[:email])
    subject = params[:subject]
    content = SendGrid::Content.new(type: 'text/plain', value: params[:text])
    mail = SendGrid::Mail.new(from, subject, to, content)

    sg = SendGrid::API.new(api_key: ENV['SENDGRID_API_KEY'])
    response = sg.client.mail._('send').post(request_body: mail.to_json)
    render json: { success: response.status_code.to_i < 300 }, status: 200
  end
end
