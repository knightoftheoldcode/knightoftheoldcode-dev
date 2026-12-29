# frozen_string_literal: true

require "minitest_helper"
require "json"
require "time"
require "yaml"
require "rexml/document"
require "tmpdir"

class TestBlog < Bridgetown::Test
  ROOT = File.expand_path("..", __dir__)

  # Every post in src/_posts, newest first, read from the files so the tests follow the content.
  POSTS = Dir[File.expand_path("../src/_posts/*.md", __dir__)].map do |path|
    front = YAML.safe_load(File.read(path)[%r{\A---\n(.*?)\n---}m, 1],
                           permitted_classes: [Date, Time])
    slug = File.basename(path, ".md").sub(%r{\A\d{4}-\d{2}-\d{2}-}, "")
    date = File.basename(path)[0, 10]
    { title: front["title"], image: front["image"], date:, time: front["date"],
      url: "/posts/#{slug}/", }
  end.sort_by { it[:time] }.reverse.freeze

  # Every HTML page in output/, parsed, by its URL path.
  def built_pages
    Dir.glob("**/*.html", base: File.join(ROOT, "output")).to_h do |file|
      url = "/#{file.sub(%r{(\A|/)index\.html\z}, '\1')}"
      [url, Nokolexbor::HTML(File.read(File.join(ROOT, "output", file)))]
    end
  end

  # The pages meant for readers and search engines.
  def visible_pages
    built_pages.reject { |_, page| page.at_css("meta[name='robots'][content='noindex']") }
  end

  describe "home page" do
    it "has one h1" do
      html get "/"

      expect(document.query_selector_all("h1").size).must_equal 1
    end

    it "lists every post, newest first" do
      html get "/"
      links = document.query_selector_all(".post-list h3 a")

      expect(links.map { it["href"] }).must_equal(POSTS.map { it[:url] })
      expect(links.map { it.text.strip }).must_equal(POSTS.map { it[:title] })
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

  describe "share cards" do
    # Read from the build, so a new page is held to the rule without being listed here.
    it "gives every visible page a 1200 x 630 PNG and points the link preview at it" do
      visible = visible_pages

      expect(visible.keys).must_include "/"
      visible.each do |url, page|
        meta = ->(name) { page.at_css("meta[property='#{name}']")&.[]("content") }
        image = meta["og:image"]

        expect(image).wont_be_nil "#{url} has no share card"
        next unless image.end_with?("/card.png") # a page can set its own image

        expect(image).must_equal "https://knightoftheoldcode.dev#{url}card.png"
        expect(meta["og:image:alt"]).wont_be_empty
        expect([meta["og:image:width"], meta["og:image:height"]]).must_equal %w[1200 630]

        png = File.binread(File.join(ROOT, "output", url, "card.png"))

        expect(png[1, 3]).must_equal "PNG"
        expect(png[16, 8].unpack("N2")).must_equal [1200, 630]
      end
    end

    it "leaves out the style guide and the error pages" do
      %w[/style-guide/ /404.html /500.html].each do |url|
        expect(built_pages.fetch(url).at_css("meta[property='og:image']")).must_be_nil
      end
    end
  end

  describe "sitemap and robots.txt" do
    it "lists every visible page in the sitemap, and nothing else, with the date it changed" do
      sitemap = REXML::Document.new(File.read(File.join(ROOT, "output/sitemap.xml")))
      entries = sitemap.root.get_elements("url")
      urls = visible_pages.keys.map { "https://knightoftheoldcode.dev#{it}" }

      expect(entries.map { it.elements["loc"].text }.sort).must_equal urls.sort
      entries.each do |entry|
        expect(Time.iso8601(entry.elements["lastmod"].text)).must_be :<=, Time.now
      end
    end

    it "points robots.txt at the sitemap" do
      robots = File.read(File.join(ROOT, "output/robots.txt"))

      expect(robots).must_include "Sitemap: https://knightoftheoldcode.dev/sitemap.xml"
      expect(robots).wont_include "Disallow"
    end
  end

  describe "security.txt" do
    it "has a private way to report a problem and an expiry less than a year out" do
      body = File.read(File.join(ROOT, "output/.well-known/security.txt"))
      expires = Time.iso8601(body[%r{^Expires: (.+)$}, 1])

      expect(body).must_match %r{^Contact: https://github\.com/.+/security/advisories/new$}
      expect(body).must_include "Canonical: https://knightoftheoldcode.dev/.well-known/security.txt"
      expect(expires).must_be :>, Time.now
      expect(expires).must_be :<, Time.now + (365 * 86_400)
    end
  end

  describe "titles, descriptions and headings" do
    it "gives every visible page its own title and description, and its own canonical URL" do
      heads = visible_pages.map do |url, page|
        descriptions = page.css("meta[name='description']")

        expect(descriptions.size).must_equal 1, url
        expect(page.at_css("link[rel='canonical']")["href"])
          .must_equal "https://knightoftheoldcode.dev#{url}"
        [page.at_css("title").text, descriptions.first["content"]]
      end

      heads.transpose.each { |values| expect(values.uniq.size).must_equal values.size }
    end

    it "has one h1 on every page, and never skips a heading level" do
      built_pages.each do |url, page|
        levels = page.css("h1, h2, h3, h4, h5, h6").map { it.name[1].to_i }

        expect(levels.count(1)).must_equal 1, url
        expect(levels.first).must_equal 1, url
        levels.each_cons(2) { |a, b| expect(b).must_be :<=, a + 1, url }
      end
    end
  end

  describe "page types" do
    it "calls only posts articles" do
      visible_pages.each do |url, page|
        post = url.start_with?("/posts/")

        expect(page.at_css("meta[property='og:type']")["content"])
          .must_equal(post ? "article" : "website")
        expect(page.css("meta[property='article:published_time']").size).must_equal(post ? 1 : 0)
      end
    end

    it "describes each page in structured data" do
      types = visible_pages.to_h do |url, page|
        data = JSON.parse(page.at_css("script[type='application/ld+json']").text)
        [url, data["@graph"].first]
      end

      expect(types["/"]["@type"]).must_equal "WebSite"
      expect(types["/about/"]["mainEntity"]["sameAs"]).wont_be_empty
      POSTS.each do |post|
        expect(types[post[:url]]["@type"]).must_equal "BlogPosting"
        expect(types[post[:url]]["headline"]).must_equal post[:title]
      end
    end
  end

  describe "about and now pages" do
    { "/about/" => "About", "/now/" => "Now" }.each do |url, title|
      it "#{url} has its title as the one h1 and is current in the nav" do
        html get url

        expect(last_response.status).must_equal 200
        h1s = document.query_selector_all("h1")

        expect(h1s.size).must_equal 1
        expect(h1s.first.text.strip).must_equal title
        expect(document.query_selector("nav a[aria-current='page']").text.strip).must_equal title
      end
    end

    it "the now page says when it was last updated" do
      html get "/now/"

      updated = document.query_selector(".prose time, article time")["datetime"]

      expect(updated).must_match(%r{\A\d{4}-\d{2}-\d{2}\z})
    end

    it "the about page has no leftover template text" do
      html get "/about/"

      expect(document.query_selector("main").text).wont_include "Bridgetown site template"
    end
  end

  describe "prompt line" do
    it "shows the page as a command, with the cursor on the home page only" do
      post = POSTS.first[:url]
      commands = { "/" => "ls posts", "/about/" => "cat about", post => "cat #{post[1..-2]}" }

      commands.each do |url, command|
        html get url
        prompt = document.query_selector(".prompt")

        expect(prompt.text.strip).must_equal "~/kotoc $ #{command}"
        expect(prompt.query_selector_all(".cursor").size).must_equal(url == "/" ? 1 : 0)
      end
    end
  end

  describe "style guide" do
    it "labels every callout" do
      html get "/style-guide/"
      labels = document.query_selector_all(".callout[role='note'] > .callout-label")

      expect(labels.map(&:text)).must_equal ["Field note", "Gotcha", "Quest log"]
      expect(document.query_selector(".callout.gotcha a")["href"]).must_equal "/about/"
    end

    it "names every code block by its file, or by its language" do
      html get "/style-guide/"
      names = document.query_selector_all(".code-block > .code-bar > .code-name")

      expect(names.map(&:text)).must_equal ["lib/die.rb", "sh", "diff", "js"]
    end

    it "stays out of search engines" do
      html get "/style-guide/"

      expect(document.query_selector("meta[name='robots']")["content"]).must_equal "noindex"
    end
  end

  describe "brand files" do
    it "copies the icons into the build as real files" do
      %w[favicon.ico favicon.svg apple-touch-icon.png].each do |name|
        path = File.join(ROOT, "output", name)

        expect(File.symlink?(path)).must_equal false
        expect(File.binread(path)).must_equal File.binread(File.join(ROOT, "brand/mark", name))
      end
    end

    it "has token files that match the script that builds them" do
      Dir.mktmpdir do |dir|
        script = File.join(ROOT, "brand/tokens/build-tokens.py")

        expect(system("python3", script, dir, out: File::NULL)).must_equal true
        %w[tokens.css tokens.json].each do |name|
          committed = File.read(File.join(ROOT, "brand/tokens", name))

          expect(File.read(File.join(dir, name))).must_equal committed
        end
      end
    end
  end

  describe "build log" do
    it "is in the footer when CI gives it a run to link to, and left out otherwise" do
      html get "/"
      link = document.query_selector("footer .build-log a")

      if ENV["BUILD_LOG_URL"]
        expect(link["href"]).must_equal ENV["BUILD_LOG_URL"]
      else
        expect(link).must_be_nil
      end
    end
  end

  describe "feed" do
    it "is an Atom feed with every post, newest first, each id its permanent URL" do
      get "/feed.xml"

      expect(last_response.status).must_equal 200
      feed = REXML::Document.new(last_response.body)

      expect(feed.root.name).must_equal "feed"
      entries = feed.root.get_elements("entry")

      expect(entries.map { it.elements["title"].text }).must_equal(POSTS.map { it[:title] })
      urls = POSTS.map { "https://knightoftheoldcode.dev#{it[:url]}" }

      expect(entries.map { it.elements["id"].text }).must_equal urls
      links = entries.map { it.elements["link[@rel='alternate']"].attributes["href"] }

      expect(links).must_equal urls
    end

    it "is linked from the head and the footer of every page" do
      ["/", "/about/", "/now/", *POSTS.map { it[:url] }].each do |url|
        html get url
        link = document.query_selector("head link[rel='alternate'][type='application/atom+xml']")

        expect(link["href"]).must_equal "https://knightoftheoldcode.dev/feed.xml"
        expect(document.query_selector("footer a[href='/feed.xml']")).wont_be_nil
      end
    end
  end
end
