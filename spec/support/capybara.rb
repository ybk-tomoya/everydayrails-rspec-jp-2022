require 'capybara/rspec'
require 'selenium-webdriver'

# 明示的に chromedriver を指定して Selenium Manager を回避
chromedriver_path = ENV['CHROMEDRIVER_PATH'] || `which chromedriver`.chomp
service = if chromedriver_path && !chromedriver_path.empty?
            Selenium::WebDriver::Service.chrome(path: chromedriver_path)
          else
            Selenium::WebDriver::Service.chrome
          end

Capybara.register_driver :selenium_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-gpu')
  options.add_argument('--window-size=1400,1400')
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options, service: service)
end

Capybara.register_driver :selenium_chrome_headless do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless=new')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-gpu')
  options.add_argument('--window-size=1400,1400')
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options, service: service)
end

Capybara.javascript_driver = :selenium_chrome_headless

RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :rack_test
  end

  config.before(:each, type: :system, js: true) do
    driven_by :selenium_chrome_headless
  end
end
