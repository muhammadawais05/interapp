module Integrations
  class Vuforia
    TARGET_WIDTH = 5

    attr_accessor :response, :request

    def initialize project=nil
      @project = project
      @client = Vws::Api.new(ENV["VU_ACCESS_KEY"], ENV["VU_SECRET_KEY"])
      byebug
    end

    def add_target
      byebug
      send_request
      handle_response
    end

    def update_target
      @request = {
        target_id: @project.target_id,
        project_name: @project.name,
        metadata: application_metadata
      }
      @response = @client.update_target(@request[:target_id], @request[:project_name], nil, nil, nil, @request[:metadata])
      log_it "update"
    end

    def update_target_metadata
      @request = {
        target_id: @project.target_id,
        metadata: application_metadata
      }
      @response = @client.update_target(@request[:target_id], nil, nil, nil, nil, @request[:metadata])
      log_it "update_metadat"
    end

    def update_rating
      data = get_traget
      rating = data["target_record"]["tracking_rating"]
      @project.tracking_rating = rating < 0 ? 0 : rating
      @project.reco_rating = data["target_record"]["reco_rating"]
      @project.save
    end

    def deativate_target
      @request = {
        target_id: @project.target_id,
        active: @project.status == "active" ? true : false
      }
      @response = @client.update_target(@request[:target_id], nil, nil, nil, @request[:active])
      log_it "deactivate_target"
    end

    def deativate_target_by_id target_id
      @request = {
        target_id: target_id,
        active: false
      }
      @response = @client.update_target(@request[:target_id], nil, nil, nil, @request[:active])
      log_it "deactivate_target_by_id"
    end

    def delete_target
      @request = {
        target_id: @project.target_id,
        active: false
      }
      if @project.status == "paused"
        @response = @client.update_target(@request[:target_id], nil, nil, nil, @request[:active])
      end
      @response = @client.delete_target @request[:target_id]
      log_it "delete_target"
    end

    def delete_target_by_id target_id
      @request = {
        target_id: target_id
      }
      @response = @client.delete_target target_id
      log_it "delete_target_by_id"
    end

    private

    def get_traget
      @request = { target_id: @project.target_id }
      @response = @client.retrieve_target @request[:target_id]
      log_it "get_target"
      JSON.parse @response
    end

    def send_request
      @request = {
        project_name: @project.name,
        image_path: get_image_path,
        target_width: TARGET_WIDTH,
        active: true,
        metadata: application_metadata
      }
      @response = @client.add_target(@request[:project_name], @request[:image_path], @request[:target_width], @request[:active], @request[:metadata])
      log_it "create_target"
    end

    def get_image_path
      if Rails.env.development? || Rails.env.test?
        image_path = @project.image_path

      else
        image_path = get_amazon_iamge_path
      end
    end

    def get_amazon_iamge_path
      tempfile = Tempfile.new([@project.image.filename.base, "." + @project.image.filename.extension])
      tempfile.binmode
      tempfile.write HTTParty.get(@project.image_path).body
      tempfile.close
      tempfile.path
    end

    def handle_response
      response = JSON.parse @response
      if response["result_code"] == "TargetCreated"
        { success: true, result: response["target_id"] }
      else
        { success: true, result: response["result_code"] }
      end
    end

    def application_metadata
      ActiveModelSerializers::SerializableResource.new(@project, serializer: ProjectSerializer::Meta).to_json
    end

    def log_it action
      IntegrationLog.create(request: @request, response: @response, api_name: "VUforia", action: action, loggable_id: @project&.id, loggable_type: "Project")
      @response
    end
  end
end
