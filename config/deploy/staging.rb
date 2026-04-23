server '52.27.243.147', user: 'deployer', roles: %w{app web db}

set :branch, 'staging'

namespace :deploy do
  after :finished, 'app:restart'
end
