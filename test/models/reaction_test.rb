require "test_helper"

class ReactionTest < ActiveSupport::TestCase
  setup do
    @post = posts(:one)
    @user = users(:jens)
  end

  test "creates reaction for user on post" do
    reaction = Reaction.create!(user: @user, reactable: @post)
    assert_equal @post, reaction.reactable
    assert_equal @user, reaction.user
  end

  test "rejects duplicate reaction by same user on same post" do
    Reaction.create!(user: @user, reactable: @post)

    assert_raises(ActiveRecord::RecordInvalid) do
      Reaction.create!(user: @user, reactable: @post)
    end
  end

  test "allows different users to react to the same post" do
    Reaction.create!(user: @user, reactable: @post)
    other = users(:chandra)
    assert_nothing_raised do
      Reaction.create!(user: other, reactable: @post)
    end
  end

  test "post.reacted_by? returns true once a user has reacted" do
    assert_not @post.reacted_by?(@user)
    Reaction.create!(user: @user, reactable: @post)
    assert @post.reacted_by?(@user)
  end

  test "destroying post destroys its reactions" do
    Reaction.create!(user: @user, reactable: @post)
    assert_difference "Reaction.count", -1 do
      @post.destroy!
    end
  end
end
