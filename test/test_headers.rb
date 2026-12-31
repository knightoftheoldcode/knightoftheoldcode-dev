# frozen_string_literal: true

require "minitest_helper"

class TestHeaders < Bridgetown::Test
  # The headers Cloudflare Pages will send, from the build.
  HEADERS = File.read(File.expand_path("../output/_headers", __dir__))
    .scan(%r{^  ([A-Z][\w-]+): (.+)$}).to_h.freeze

  describe "security headers" do
    it "have a policy that allows nothing inline and no other site" do
      policy = HEADERS.fetch("Content-Security-Policy")

      expect(policy).must_include "default-src 'none'"
      expect(policy).must_include "frame-ancestors 'none'"
      expect(policy).wont_match %r{unsafe|https?:|\*}
    end

    it "include the rest of the set" do
      expect(HEADERS["Strict-Transport-Security"]).must_equal "max-age=31536000"
      expect(HEADERS["X-Content-Type-Options"]).must_equal "nosniff"
      %w[X-Frame-Options Referrer-Policy Permissions-Policy].each do |name|
        expect(HEADERS.keys).must_include name
      end
    end
  end
end
