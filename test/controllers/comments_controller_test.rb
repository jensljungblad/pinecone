require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @account = accounts(:default)
    @account.update!(enable_comments: true)
    @post = posts(:one)
    @user = users(:chandra)
    @user.update!(password: "password")
    post session_path, params: { username: @user.username, password: "password" }
  end

  test "POST creates a comment" do
    assert_difference -> { @post.comments.count }, 1 do
      post post_comments_path(@post), params: { comment: { body: "Nice photo" } }
    end
    assert_response :redirect
  end

  test "a blank comment shows the error under the comment box" do
    assert_no_difference -> { @post.comments.count } do
      post post_comments_path(@post), params: { comment: { body: "   " } }
    end
    assert_response :unprocessable_entity
    assert_nil flash[:alert]
    assert_select "textarea#comment-box[aria-invalid=true][aria-describedby=comment_body_error]"
    assert_select "#comment_body_error", text: "Comment can't be blank"
    assert_select ".comment", count: @post.comments.count
  end

  test "DELETE removes the user's own comment" do
    comment = Comment.create!(user: @user, commentable: @post, body: "mine")

    assert_difference -> { @post.comments.count }, -1 do
      delete post_comment_path(@post, comment)
    end
  end

  test "DELETE does nothing for someone else's comment when not admin" do
    other = users(:jens)
    other.update!(password: "password")
    comment = Comment.create!(user: other, commentable: @post, body: "theirs")

    assert_no_difference -> { @post.comments.count } do
      delete post_comment_path(@post, comment)
    end
  end

  test "admin can delete any comment" do
    other = users(:jens) # admin
    other.update!(password: "password")
    comment = Comment.create!(user: @user, commentable: @post, body: "victim")

    delete session_path
    post session_path, params: { username: other.username, password: "password" }

    assert_difference -> { @post.comments.count }, -1 do
      delete post_comment_path(@post, comment)
    end
  end

  test "redirects when comments are disabled" do
    @account.update!(enable_comments: false)

    post post_comments_path(@post), params: { comment: { body: "hi" } }
    assert_redirected_to posts_path
    assert_equal 0, @post.comments.count
  end
end
