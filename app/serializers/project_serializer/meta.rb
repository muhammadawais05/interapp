module ProjectSerializer
  class Meta < ActiveModel::Serializer
    attributes :id, :orientation, :template, :audio_link, :public_video_url, :gif_link, :fb_link, :insta_link, :web_link,
               :gallery_image_ids, :selected_links, :custom_links

    def gallery_image_ids
      object.gallery_images.pluck :id
    end

    def audio_link
      Rails.env == 'production' ? object.audio.url : ""
    end

    def custom_links
      ActiveModelSerializers::SerializableResource.new(object.custom_links, each_serializer: CustomLinksSerializer::Basic)
    end
  end
end
