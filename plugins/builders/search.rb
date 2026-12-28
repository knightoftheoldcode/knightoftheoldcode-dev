# frozen_string_literal: true

require "json"
require "open3"
require "time"

# Template helpers for search engines: the pages the sitemap lists, when each one last changed,
# and the structured data (JSON-LD) in the head.
class Builders::Search < SiteBuilder
  def build
    helper :visible_pages
    helper :last_changed
    helper :structured_data
  end

  # Every HTML page not marked `noindex`, the same rule as the share cards.
  def visible_pages
    site.resources
      .select { it.destination&.output_ext == ".html" && !it.data.noindex }
      .sort_by(&:relative_url)
  end

  # When the page's file last changed in git, so nobody has to keep a date up to date. The home
  # page lists the posts, so it changes when they do.
  def last_changed(page)
    files = [page]
    files += site.collections.posts.resources if page.relative_url == "/"
    files.map { committed_at(it) }.max
  end

  def structured_data(page)
    data = { "@context" => "https://schema.org", "@graph" => graph(page) }
    # Escaping "<" keeps any text in a title from closing the script tag.
    json = JSON.generate(data).gsub("<", '\u003c')
    %(<script type="application/ld+json">#{json}</script>).html_safe
  end

  private

  # A file not committed yet counts as changed now, but a post never before it was published.
  def committed_at(page)
    @committed_at ||= {}
    file = page.model.origin.original_path.to_s
    @committed_at[file] ||= begin
      changed = git("log", "-1", "--format=%cI", "--", file)
      time = changed.empty? ? Time.now : Time.parse(changed)
      page.collection.label == "posts" ? [time, page.date.to_time].max : time
    end
  end

  # A shallow clone gives every file the date of its one commit, so don't publish those.
  def git(*)
    @shallow ||= run_git("rev-parse", "--is-shallow-repository")
    raise "The sitemap needs the whole git history: git fetch --unshallow" if @shallow == "true"

    run_git(*)
  end

  def run_git(*)
    out, error, status = Open3.capture3("git", "-C", site.root_dir, *)
    raise "git failed: #{error}" unless status.success?

    out.strip
  end

  def graph(page)
    if page.relative_url == "/"
      [website, person]
    elsif page.collection.label == "posts"
      [posting(page), person]
    elsif page.relative_url == "/about/"
      [{ "@type" => "ProfilePage", "url" => page.absolute_url, "mainEntity" => person }]
    else
      [{ "@type" => "WebPage", "url" => page.absolute_url, "name" => page.data.title,
         "description" => page.data.description, "author" => person, }]
    end
  end

  def home = "#{site.config.url}/"

  def person
    { "@type" => "Person", "@id" => "#{home}#person", "name" => site.metadata.author,
      "alternateName" => site.metadata.title, "url" => "#{home}about/",
      "sameAs" => site.metadata.profiles, }
  end

  def website
    { "@type" => "WebSite", "@id" => "#{home}#website", "url" => home,
      "name" => site.metadata.title, "description" => site.metadata.description,
      "publisher" => { "@id" => "#{home}#person" }, }
  end

  def posting(post)
    image = post.data.image
    image = image["path"] if image.is_a?(Hash)
    { "@type" => "BlogPosting", "headline" => post.data.title,
      "description" => post.data.description, "url" => post.absolute_url,
      "mainEntityOfPage" => post.absolute_url,
      "image" => (URI.join(home, image).to_s if image),
      "datePublished" => post.date.iso8601, "dateModified" => last_changed(post).iso8601,
      "author" => { "@id" => "#{home}#person" }, "publisher" => { "@id" => "#{home}#person" }, }
      .compact
  end
end
