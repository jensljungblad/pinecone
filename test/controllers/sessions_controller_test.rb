require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "sign in page" do
    get new_session_path

    assert_response :success
    assert_select "h1", "Sign in to Jens’s photos"
  end

  test "wrong password shows a message" do
    users(:chandra).update!(password: "password")
    post session_path, params: { username: "chandra", password: "nope" }
    follow_redirect!

    assert_select ".flash", text: /Invalid username or password/
  end

  test "signing in and out shows no message" do
    users(:chandra).update!(password: "password")

    post session_path, params: { username: "chandra", password: "password" }
    follow_redirect!
    assert_response :success
    assert_select ".flash", 0

    delete session_path
    follow_redirect!
    assert_select ".flash", 0
  end
end
