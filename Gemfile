source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '2.6.3'

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem 'rails', '~> 5.2.2'
gem 'pg'
gem 'puma', '~> 3.11'
gem 'uglifier', '>= 1.3.0'
gem 'activeadmin'
gem 'devise'
gem 'jbuilder', '~> 2.5'
gem 'vws', git: "https://github.com/anasmasood94/vws"
gem 'aws-sdk-s3'
gem 'figaro'

gem "httparty"
gem 'whenever', require: false
gem 'will_paginate', '~> 3.1.0'
gem 'firebase'
gem 'mini_magick'
gem 'sidekiq'
gem 'active_model_serializers', '~> 0.10.0'
gem 'responders'
gem 'cancancan', '~> 2.0'
gem 'stripe-rails'


# Front end
gem 'jquery-rails'
gem 'sass-rails', '~> 5.0'
gem 'coffee-rails', '~> 4.2'
gem "haml-rails", "~> 1.0"
gem 'bootstrap', '~> 4.3.1'
gem 'material_icons'


# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', '>= 1.1.0', require: false

group :development, :test do
  gem 'byebug', platforms: [:mri, :mingw, :x64_mingw]
  gem "letter_opener"
end

group :development do
  gem 'web-console', '>= 3.3.0'
  gem 'listen', '>= 3.0.5', '< 3.2'
  gem 'spring'
  gem 'spring-watcher-listen', '~> 2.0.0'
end

group :test do
  gem 'capybara', '>= 2.15'
  gem 'selenium-webdriver'
  gem 'chromedriver-helper'
end

group :development do
  gem 'capistrano', require: false
  gem 'capistrano-rails', require: false
  gem 'capistrano-bundler', require: false
  gem 'rvm1-capistrano3', require: false
  gem 'capistrano-sidekiq', require: false
end


# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: [:mingw, :mswin, :x64_mingw, :jruby]
gem 'sendgrid-ruby'
