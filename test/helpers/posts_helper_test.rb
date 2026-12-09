require "test_helper"

class PostsHelperTest < ActionView::TestCase
  test "friendly_date" do
    travel_to Time.zone.local(2026, 11, 30, 12) do
      assert_equal "Today", friendly_date(1.hour.ago)
      assert_equal "Thursday", friendly_date(Time.zone.local(2026, 11, 26, 9))
      assert_equal "Oct 14", friendly_date(Time.zone.local(2026, 10, 14))
      assert_equal "Oct 14, 2025", friendly_date(Time.zone.local(2025, 10, 14))
    end
  end

  test "short_time_ago" do
    travel_to Time.zone.local(2026, 11, 30, 12) do
      assert_equal "45m", short_time_ago(45.minutes.ago)
      assert_equal "2h", short_time_ago(2.hours.ago)
      assert_equal "3d", short_time_ago(3.days.ago)
      assert_equal "Oct 14", short_time_ago(Time.zone.local(2026, 10, 14))
    end
  end

  test "liked_by_sentence lists you first, then the others in the order they liked" do
    post = posts(:one)
    assert_nil liked_by_sentence(post, viewer: users(:jens))

    Reaction.create!(user: users(:chandra), reactable: post, created_at: 2.hours.ago)
    assert_equal "Liked by Chandra", liked_by_sentence(post.reload, viewer: users(:jens))

    Reaction.create!(user: users(:jens), reactable: post, created_at: 1.hour.ago)
    assert_equal "Liked by You and Chandra", liked_by_sentence(post.reload, viewer: users(:jens))
    assert_equal "Liked by Chandra and Jens", liked_by_sentence(post, viewer: nil)

    3.times { |i| Reaction.create!(user: User.create!(username: "u#{i}", name: "User #{i}"), reactable: post) }
    assert_equal "Liked by You, Chandra and 3 others", liked_by_sentence(post.reload, viewer: users(:jens))
  end
end
