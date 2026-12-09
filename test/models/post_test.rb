require "test_helper"

class PostTest < ActiveSupport::TestCase
  test "preview is the first photo" do
    post = posts(:one)
    first = add_photo(post, :portrait)
    add_photo(post, :portrait)
    assert_equal first, post.reload.preview_photo

    assert_nil Post.new.preview_photo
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
