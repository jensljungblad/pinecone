require "test_helper"

Capybara.enable_aria_label = true

# Capybara 3.40 clears storage with Storage.clearDataForOrigin(origin: "*"),
# which Chrome 158+ rejects. Clear cookies instead until a fixed Capybara ships
# (teamcapybara/capybara#2865).
module ChromeStorageClearFix
  def execute_cdp(command, **params)
    if command == "Storage.clearDataForOrigin" && params[:origin] == "*"
      super("Network.clearBrowserCookies")
    else
      super
    end
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageClearFix)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    # screen_size only applies to the first browser; after_teardown starts new ones.
    options.add_argument("--window-size=1400,1400")
  end

  # A fresh browser for every test: in headless Chrome 158, keystrokes are
  # sometimes dropped in a browser that has already submitted a like.
  def after_teardown
    super
    page.driver.quit
  end
end
