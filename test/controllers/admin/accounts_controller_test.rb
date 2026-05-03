require "test_helper"

class Admin::AccountsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:jens)
    @admin.update!(password: "password")
    post session_path, params: { username: @admin.username, password: "password" }
  end

  test "GET edit renders" do
    get edit_admin_account_path
    assert_response :success
  end

  test "PATCH update toggles settings" do
    account = accounts(:default)
    assert_not account.enable_comments
    assert_not account.enable_reactions

    patch admin_account_path, params: {
      account: { enable_comments: "1", enable_reactions: "1" }
    }

    assert_redirected_to edit_admin_account_path
    account.reload
    assert account.enable_comments
    assert account.enable_reactions
  end

  test "non-admin is denied" do
    delete session_path
    chandra = users(:chandra)
    chandra.update!(password: "password")
    post session_path, params: { username: chandra.username, password: "password" }

    get edit_admin_account_path
    assert_redirected_to posts_path
  end
end
