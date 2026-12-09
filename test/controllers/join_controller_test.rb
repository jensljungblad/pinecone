require "test_helper"

class JoinControllerTest < ActionDispatch::IntegrationTest
  setup { @code = accounts(:default).join_code }

  test "invite page" do
    get join_path(join_code: @code)

    assert_response :success
    assert_select "h1", "You’re invited to Jens’s photos"
  end

  test "joining signs you in" do
    assert_difference -> { User.count } do
      post join_path(join_code: @code), params: { user: { name: "Mom", username: "mom", password: "password" } }
    end
    assert_redirected_to posts_path
  end

  test "invalid details re-render the form" do
    post join_path(join_code: @code), params: { user: { name: "", username: "chandra", password: "password" } }

    assert_response :unprocessable_entity
    assert_select "input#user_name[aria-invalid=true]"
    assert_select "#user_name_error", text: "Name can't be blank"
  end

  test "an old link doesn't work" do
    get join_path(join_code: "OLD-CODE")
    assert_response :not_found
  end
end
