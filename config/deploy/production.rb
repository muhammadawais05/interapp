server '54.70.22.233', user: 'deployer', roles: %w{app web db}

set :branch, 'master'

namespace :deploy do
  after :finished, 'app:restart'
end
