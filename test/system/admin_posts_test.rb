require "application_system_test_case"

class AdminPostsTest < ApplicationSystemTestCase
  test "create a post with a photo" do
    owner = users(:jens)
    owner.update!(password: "password")
    visit new_session_path
    fill_in "Username", with: owner.username
    fill_in "Password", with: "password"
    click_on "Sign in"
    assert_selector ".site-header"

    visit new_admin_post_path
    find("input[type=file]", visible: :all).attach_file(file_fixture("landscape.jpg"), make_visible: true)
    assert_selector ".attachment-item img", count: 1
    fill_in "Caption", with: "Sunday walk"
    click_on "Post to my site"

    assert_text "Posted."
    post = Post.order(:created_at).last
    assert_equal "Sunday walk", post.message
    assert_equal 1, post.attachments.count
  end
end
