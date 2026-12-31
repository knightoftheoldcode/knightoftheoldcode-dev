# frozen_string_literal: true

require "minitest_helper"
require "yaml"

class TestResume < Bridgetown::Test
  RESUME = YAML.safe_load_file(File.expand_path("../src/_data/resume.yml", __dir__))

  describe "resume page" do
    it "has the name as its one h1 and every role in the data file" do
      html get "/resume/"
      text = document.query_selector("main").text

      expect(document.query_selector_all("h1").map { it.text.strip }).must_equal [RESUME["name"]]
      RESUME["experience"].each do |job|
        expect(text).must_include job["company"]
        job["roles"].each { expect(text).must_include it["title"] }
      end
      RESUME["earlier"]["roles"].each { expect(text).must_include it["company"] }
    end

    it "has no phone number or street address on the public copy" do
      html get "/resume/"
      text = document.query_selector("main").text

      expect(text).wont_match(%r{\(?\d{3}\)?[ .-]\d{3}[ .-]\d{4}})
      expect(text).wont_match(%r{\d+ \w+ (Street|St|Avenue|Ave|Road|Rd|Drive|Dr|Lane|Ln)\b})
    end

    it "is a quiet link: in the footer and on About, not in the main nav" do
      html get "/about/"

      expect(document.query_selector_all("nav[aria-label='Main'] a").map { it["href"] })
        .wont_include "/resume/"
      expect(document.query_selector(".site-footer a[href='/resume/']")).wont_be_nil
      expect(document.query_selector(".prose a[href='/resume/']")).wont_be_nil
    end
  end
end
