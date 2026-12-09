require "test_helper"

class Admin::PostsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:jens) }

  test "sidebar has view my site and sign out" do
    get admin_posts_path

    assert_select ".admin-sidebar__footer a[href=?]", root_path, text: "View my site →"
    assert_select ".admin-sidebar__footer button", "Sign out"
  end

  test "lists posts with a thumbnail and photo count" do
    add_photo(posts(:one))

    get admin_posts_path

    assert_response :success
    assert_select "h1", "Posts"
    assert_select "##{dom_id(posts(:one))} img.admin-post__thumb"
    assert_select "##{dom_id(posts(:one))}", text: /1 photo/
    assert_select "##{dom_id(posts(:two))}", text: /0 photos/
  end

  test "new post form" do
    get new_admin_post_path

    assert_response :success
    assert_select "textarea[name=?]", "post[message]"
    assert_select "button.attachment-add", text: /Add photos/
    assert_select "input[type=submit][value=?]", "Post to my site"
    assert_select ".audience", text: /the 1 person on your site/
  end

  test "create a post" do
    assert_difference -> { Post.count } do
      post admin_posts_path, params: { post: { message: "Hello" } }
    end
    assert_redirected_to admin_posts_path
  end

  test "create a post with photos and no caption" do
    file = fixture_file_upload("landscape.jpg", "image/jpeg")
    assert_difference -> { Post.count } do
      post admin_posts_path, params: { post: { message: "", attachments_attributes: [ { file: file, position: 0 } ] } }
    end
    assert_redirected_to admin_posts_path
    assert_equal "", Post.newest_first.first.message
  end

  test "invalid post re-renders with errors" do
    post admin_posts_path, params: { post: { message: " " } }

    assert_response :unprocessable_entity
    assert_select ".form-errors", text: /Add a photo or a caption/
  end

  test "edit page can delete the post" do
    get edit_admin_post_path(posts(:one))

    assert_select "input[type=submit][value=?]", "Save changes"
    assert_select "form[action=?] button", admin_post_path(posts(:one)), text: "Delete post"
  end

  test "members can't reach admin" do
    delete session_path
    sign_in_as users(:chandra)

    get admin_posts_path
    assert_redirected_to posts_path
  end
end
