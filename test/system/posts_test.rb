require "application_system_test_case"

class PostsTest < ApplicationSystemTestCase
  setup do
    accounts(:default).update!(enable_reactions: true, enable_comments: true)
    @user = users(:chandra)
    @user.update!(password: "password")
    @post = posts(:one)
    add_photo(@post, :landscape)
    add_photo(@post, :portrait)
  end

  test "open a post from the feed and like it" do
    visit new_session_path
    fill_in "Username", with: @user.username
    fill_in "Password", with: "password"
    click_on "Sign in"

    within "##{dom_id(@post)}" do
      assert_selector "img.photo", count: 1
      assert_link "+1 more"
      click_on "Open post →"
    end

    assert_selector ".photos img.photo", count: 2
    click_on "0 likes"
    assert_selector ".like-button[aria-pressed='true']", text: "1 like"
    assert_text "Chandra liked this"
  end
end
