# frozen_string_literal: true

require "json"
require "open3"

# Gives every visible page a branded share card at <page url>/card.png, and points the page's
# og:image at it. Visible means any HTML page not marked `noindex`, so new pages are covered
# without being listed. A page with its own `image` in front matter keeps that one instead.
# scripts/share-cards.js draws the cards in Chrome. `bin/bridgetown start` skips the drawing,
# so writing a post stays fast and doesn't need Chrome.
class Builders::ShareCards < SiteBuilder
  priority :high # before the feed and the head read the image

  def build
    cards = {}

    generator do
      pages = site.resources.select { visible?(it) && !it.data.image }
      cards = pages.to_h { [card_path(it), card(it)] }
      pages.each { it.data.image = image(it) }
    end

    hook :site, :post_write do |site|
      draw(site, cards) unless site.config.watch || cards.empty?
    end
  end

  private

  def visible?(page) = page.destination&.output_ext == ".html" && !page.data.noindex

  def card_path(page) = File.join(page.relative_url.delete_suffix(".html"), "card.png")

  # Posts show their category above the title. Other pages show their description below it.
  def card(page)
    if page.collection.label == "posts"
      { title: page.data.title, category: category(page) }
    elsif page.relative_url == "/"
      { title: site.metadata.title, description: site.metadata.description }
    else
      { title: page.data.title, description: page.data.description }
    end
  end

  # The post's first category in words: "building-in-public" is "Building in public".
  def category(post) = post.data.categories&.first.to_s.tr("-", " ").capitalize

  def image(page)
    title, category, description = card(page).values_at(:title, :category, :description)
    alt = [title, category, description&.strip&.chomp("."), site.metadata.title]
      .compact.reject(&:empty?).uniq.join(". ")
    { "path" => card_path(page), "width" => 1200, "height" => 630, "alt" => alt }
  end

  def draw(site, cards)
    input = {
      name: site.metadata.title,
      domain: URI(site.config.url).host,
      cards: cards.map { |path, card| card.merge(file: site.in_dest_dir(path)) },
    }
    log, status = Open3.capture2e("node", site.in_root_dir("scripts/share-cards.js"),
                                  stdin_data: JSON.generate(input))
    raise "Share cards failed:\n#{log}" unless status.success?

    Bridgetown.logger.info "Share cards:", log.strip
  end
end
