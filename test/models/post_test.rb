require "test_helper"

class PostTest < ActiveSupport::TestCase
  test "preview is the first photo" do
    post = posts(:one)
    first = add_photo(post, :portrait)
    add_photo(post, :portrait)
    assert_equal first, post.reload.preview_photo

    assert_nil Post.new.preview_photo
  end

  test "needs a message, photos, or both" do
    assert Post.new(message: "Just words").valid?

    photo_only = Post.new
    photo_only.attachments.new.file.attach(io: file_fixture("landscape.jpg").open, filename: "landscape.jpg")
    assert photo_only.valid?

    empty = Post.new(message: "  ")
    assert_not empty.valid?
    assert_includes empty.errors[:base], "Add a photo or a message."
  end

  test "can't remove every photo from a post with no message" do
    post = posts(:one)
    photo = add_photo(post)
    post.update!(message: "")

    assert_not post.update(attachments_attributes: [ { id: photo.id, _destroy: "1" } ])
  end

  test "newer and older" do
    older = posts(:one)
    newer = posts(:two)
    older.update!(created_at: 2.days.ago)
    newer.update!(created_at: 1.day.ago)

    assert_equal newer, older.newer
    assert_nil older.older
    assert_equal older, newer.older
    assert_nil newer.newer
  end
end
