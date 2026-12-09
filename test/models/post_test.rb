require "test_helper"

class PostTest < ActiveSupport::TestCase
  test "landscape photos get their own row, portraits sit in pairs" do
    post = posts(:one)
    landscape = add_photo(post, :landscape)
    portrait_a = add_photo(post, :portrait)
    portrait_b = add_photo(post, :portrait)
    lone_portrait = add_photo(post, :portrait)

    assert_equal [ [ landscape ], [ portrait_a, portrait_b ], [ lone_portrait ] ], post.reload.photo_rows
  end

  test "a portrait after a landscape starts a new row" do
    post = posts(:one)
    portrait = add_photo(post, :portrait)
    landscape = add_photo(post, :landscape)
    next_portrait = add_photo(post, :portrait)

    assert_equal [ [ portrait ], [ landscape ], [ next_portrait ] ], post.reload.photo_rows
  end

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
