require 'active_record'
require 'rails-archiver'

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
end
