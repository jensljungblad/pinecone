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

  test "like a post from the feed and open it" do
    sign_in

    within "##{dom_id(@post)}" do
      assert_selector "img.photo", count: 1
      assert_link "+1 more"
      click_on "Like"
      assert_button "Unlike"
    end

    visit post_path(@post)
    assert_selector "h1.post-header__title"
    assert_text "1 like"
    assert_text "Chandra liked this"
  end

  private

  def sign_in
    visit new_session_path
    fill_in "Username", with: @user.username
    fill_in "Password", with: "password"
    click_on "Sign in"
    assert_selector ".site-header"
  end
end
