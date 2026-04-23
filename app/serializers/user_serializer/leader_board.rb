module UserSerializer
  class LeaderBoard < ActiveModel::Serializer
    attributes :id, :username, :score
  end
end
