ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    def add_photo(post, kind = :landscape, position: post.attachments.count)
      width, height = kind == :portrait ? [ 600, 900 ] : [ 1200, 800 ]
      attachment = post.attachments.new(position: position)
      attachment.file.attach(io: file_fixture("#{kind}.jpg").open, filename: "#{kind}.jpg")
      attachment.save!
      attachment.file.blob.update!(metadata: { identified: true, analyzed: true, width: width, height: height })
      attachment
    end
  end
end

class ActionDispatch::IntegrationTest
  def sign_in_as(user)
    user.update!(password: "password")
    post session_path, params: { username: user.username, password: "password" }
  end
end
