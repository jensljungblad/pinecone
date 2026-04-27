require "test_helper"

class SetupControllerTest < ActionDispatch::IntegrationTest
  test "GET /setup renders the form when no account exists" do
    Membership.delete_all
    User.delete_all
    Account.delete_all

    get setup_path
    assert_response :success
    assert_select "form"
  end

  test "GET /setup redirects to root when an account exists" do
    get setup_path
    assert_redirected_to root_path
  end

  test "POST /setup creates account and admin, signs in, redirects to root" do
    Membership.delete_all
    User.delete_all
    Account.delete_all

    post setup_path, params: {
      setup: {
        username: "admin",
        name: "Admin User",
        password: "password",
        enable_comments: "1",
        enable_reactions: "0"
      }
    }

    assert_redirected_to admin_root_path
    assert_equal 1, Account.count
    assert User.find_by(username: "admin").admin?
    assert Account.first.enable_comments
    assert_not Account.first.enable_reactions
  end

  test "POST /setup re-renders with errors on invalid input" do
    Membership.delete_all
    User.delete_all
    Account.delete_all

    post setup_path, params: {
      setup: { username: "", name: "", password: "" }
    }

    assert_response :unprocessable_entity
    assert_equal 0, Account.count
  end

  test "any request redirects to /setup when no account exists" do
    Membership.delete_all
    User.delete_all
    Account.delete_all

    get root_path
    assert_redirected_to setup_path
  end

  test "health check works without an account" do
    Membership.delete_all
    User.delete_all
    Account.delete_all

    get "/up"
    assert_response :success
  end
end
