module CustomLinksSerializer
  class Basic < ActiveModel::Serializer
    attributes :link, :icon_id

    def icon_id
      object.icon.id if object.icon.attached?
    end
  end
end
