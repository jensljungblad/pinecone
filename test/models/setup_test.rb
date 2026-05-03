require "test_helper"

class SetupTest < ActiveSupport::TestCase
  setup do
    Membership.delete_all
    User.delete_all
    Account.delete_all
  end

  test "save creates account, admin user, default circles" do
    Share.delete_all
    Circle.delete_all

    setup = Setup.new(
      username: "admin",
      name: "Admin User",
      password: "password",
      enable_comments: "1",
      enable_reactions: "0"
    )

    assert setup.save
    assert_equal 1, Account.count
    assert_equal 1, User.count

    assert Account.first.enable_comments
    assert_not Account.first.enable_reactions

    assert_equal "admin", setup.user.username
    assert setup.user.admin?

    assert_equal Setup::DEFAULT_CIRCLE_NAMES.sort, Circle.pluck(:name).sort
    assert_equal Setup::DEFAULT_CIRCLE_NAMES.sort, setup.circles.map(&:name).sort
  end

  test "save returns false and propagates errors when user is invalid" do
    setup = Setup.new(username: "", name: "", password: "")

    assert_not setup.save
    assert setup.errors.any?
    assert_equal 0, Account.count, "transaction should roll back"
    assert_equal 0, User.count
  end

  test "save rolls back account when user creation fails" do
    setup = Setup.new(username: "ok", name: "Ok", password: "short")

    assert_not setup.save
    assert_equal 0, Account.count
  end

  test "settings default to false when omitted" do
    setup = Setup.new(username: "admin", name: "Admin", password: "password")

    assert setup.save
    assert_not Account.first.enable_comments
    assert_not Account.first.enable_reactions
  end
end
