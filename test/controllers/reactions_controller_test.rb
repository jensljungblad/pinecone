require "test_helper"

class ReactionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @account = accounts(:default)
    @account.update!(enable_reactions: true)
    @post = posts(:one)
    @user = users(:chandra)
    post session_path, params: { username: @user.username, password: "password" }
  end

  test "POST creates reaction when not yet reacted" do
    @user.update!(password: "password")
    post session_path, params: { username: @user.username, password: "password" }

    assert_difference -> { @post.reactions.count }, 1 do
      post post_reaction_path(@post)
    end
    assert_redirected_to posts_path
  end

  test "POST is idempotent — no second reaction created" do
    @user.update!(password: "password")
    post session_path, params: { username: @user.username, password: "password" }
    Reaction.create!(user: @user, reactable: @post)

    assert_no_difference -> { @post.reactions.count } do
      post post_reaction_path(@post)
    end
  end

  test "DELETE removes the user's reaction" do
    @user.update!(password: "password")
    post session_path, params: { username: @user.username, password: "password" }
    Reaction.create!(user: @user, reactable: @post)

    assert_difference -> { @post.reactions.count }, -1 do
      delete post_reaction_path(@post)
    end
  end

  test "404s when reacting to a post the user can't see" do
    @user.update!(password: "password")
    post session_path, params: { username: @user.username, password: "password" }
    invisible = posts(:two) # only shared with Friends; chandra is in Family

    post post_reaction_path(invisible)
    assert_response :not_found
    assert_equal 0, invisible.reactions.count
  end

  test "redirects when reactions are disabled" do
    @user.update!(password: "password")
    post session_path, params: { username: @user.username, password: "password" }
    @account.update!(enable_reactions: false)

    post post_reaction_path(@post)
    assert_redirected_to posts_path
    assert_equal 0, @post.reactions.count
  end
end
