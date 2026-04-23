module Integrations
  class MpzMail
    include HTTParty
    base_uri 'https://api.mpzmail.com'

    def create_user user
      @request = {
        "emailAddress" => user.email,
        "customFields" => {
          "20570" => user.first_name,
          "20571" => user.last_name,
          "20576" => user.phone_number
        }
      }

      if user.subscription.blank?
        group_id = "114936" #Freemium member group's id on transpond
      else
        group_id = user.app_user ? "98714" : "68331"
      end
      @response = self.class.post("/group/#{group_id}/subscriber", headers: required_headers, body: @request.to_json)
      log_it "create user", user
    end

    private

    def required_headers
      {'x-access-token' => ENV['MPZ_TOKEN'], 'Content-Type' => 'application/json'}
    end

    def log_it action, object
      return unless Rails.env.production?
      IntegrationLog.create(request: @request, response: @response.body, api_name: "MPZMail", action: action, loggable_id: object&.id, loggable_type: object&.class)
      @response
    end
  end
end
