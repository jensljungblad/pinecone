class Setup
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :username, :string
  attribute :name, :string
  attribute :password, :string
  attribute :enable_comments, :boolean, default: false
  attribute :enable_reactions, :boolean, default: false

  attr_reader :user

  def save
    ActiveRecord::Base.transaction do
      Account.create!(enable_comments: enable_comments, enable_reactions: enable_reactions)
      @user = User.create!(username: username, name: name, password: password, admin: true)
    end
    true
  rescue ActiveRecord::RecordInvalid => e
    e.record.errors.each { |error| errors.add(error.attribute, error.message) }
    false
  end

  def save!
    save || raise("Setup failed: #{errors.full_messages.to_sentence}")
  end
end
