require "test_helper"

class CommentTest < ActiveSupport::TestCase
  setup do
    @post = posts(:one)
    @user = users(:jens)
  end

  test "creates a comment on a post" do
    comment = Comment.create!(user: @user, commentable: @post, body: "Nice!")
    assert_equal @post, comment.commentable
    assert_equal @user, comment.user
  end

  test "requires body" do
    comment = Comment.new(user: @user, commentable: @post, body: "")
    assert_not comment.valid?
    assert_includes comment.errors[:body], "can't be blank"
  end

  test "post.comments returns comments in created order" do
    older = Comment.create!(user: @user, commentable: @post, body: "first", created_at: 2.days.ago)
    newer = Comment.create!(user: @user, commentable: @post, body: "second", created_at: 1.day.ago)
    assert_equal [ older, newer ], @post.comments.to_a
  end

  test "destroying post destroys its comments" do
    Comment.create!(user: @user, commentable: @post, body: "bye")
    assert_difference "Comment.count", -1 do
      @post.destroy!
    end
  end
end
