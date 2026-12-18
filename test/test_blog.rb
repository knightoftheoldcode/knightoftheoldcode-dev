require "minitest_helper"
require "yaml"

class TestBlog < Bridgetown::Test
  # Every post in src/_posts, newest first, read from the files so the tests follow the content.
  POSTS = Dir[File.expand_path("../src/_posts/*.md", __dir__)].map do |path|
    front = YAML.safe_load(File.read(path)[/\A---\n(.*?)\n---/m, 1], permitted_classes: [Date, Time])
    slug = File.basename(path, ".md").sub(/\A\d{4}-\d{2}-\d{2}-/, "")
    { title: front["title"], date: File.basename(path)[0, 10], url: "/posts/#{slug}/" }
  end.sort_by { _1[:date] }.reverse.freeze

  describe "home page" do
    it "has one h1" do
      html get "/"
      expect(document.query_selector_all("h1").size).must_equal 1
    end

    it "lists every post, newest first" do
      html get "/"
      links = document.query_selector_all(".post-list h3 a")
      expect(links.map { _1["href"] }).must_equal POSTS.map { _1[:url] }
      expect(links.map { _1.text.strip }).must_equal POSTS.map { _1[:title] }
    end

    it "marks Posts as the current page in the nav" do
      html get "/"
      expect(document.query_selector("nav a[aria-current='page']").text.strip).must_equal "Posts"
    end
  end

  describe "post pages" do
    it "each have the post's title as the one h1, its date and a link back" do
      POSTS.each do |post|
        html get post[:url]
        expect(last_response.status).must_equal 200
        h1s = document.query_selector_all("h1")
        expect(h1s.size).must_equal 1
        expect(h1s.first.text.strip).must_equal post[:title]
        expect(document.query_selector("article time")["datetime"]).must_equal post[:date]
        expect(document.query_selector(".back a")["href"]).must_equal "/"
      end
    end
  end
end
