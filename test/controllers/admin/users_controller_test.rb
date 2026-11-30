require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:jens) }

  test "lists members but not the owner" do
    get admin_users_path

    assert_response :success
    assert_select "##{dom_id(users(:chandra))}", text: /Chandra/
    assert_select "##{dom_id(users(:jens))}", 0
    assert_select "input[readonly][value=?]", join_url(join_code: accounts(:default).join_code)
  end

  test "remove a member" do
    assert_difference -> { User.count }, -1 do
      delete admin_user_path(users(:chandra))
    end
    assert_redirected_to admin_users_path
  end

  test "the owner can't be removed" do
    assert_no_difference -> { User.count } do
      delete admin_user_path(users(:jens))
    end
    assert_response :not_found
  end

  test "make a new invite link" do
    old_code = accounts(:default).join_code

    post admin_invite_link_path

    assert_redirected_to admin_users_path
    assert_not_equal old_code, accounts(:default).reload.join_code
  end
end
