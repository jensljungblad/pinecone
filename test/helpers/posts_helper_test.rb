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
end
