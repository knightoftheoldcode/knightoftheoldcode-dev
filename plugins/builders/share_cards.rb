# frozen_string_literal: true

require "json"
require "open3"

# Gives every post a branded share card at /posts/<slug>/card.png, and points the post's
# og:image at it. A post with its own `image` in front matter keeps that one instead.
# scripts/share-cards.js draws the cards in Chrome. `bin/bridgetown start` skips the drawing,
# so writing a post stays fast and doesn't need Chrome.
class Builders::ShareCards < SiteBuilder
  priority :high # before the feed and the head read the image

  def build
    cards = {}

    generator do
      posts = site.collections.posts.resources.reject { it.data.image }
      cards = posts.to_h { [card_path(it), { title: it.data.title, category: category(it) }] }
      posts.each { it.data.image = image(it) }
    end

    hook :site, :post_write do |site|
      draw(site, cards) unless site.config.watch || cards.empty?
    end
  end

  private

  def card_path(post) = "#{post.relative_url}card.png"

  # The post's first category in words: "building-in-public" is "Building in public".
  def category(post) = post.data.categories&.first.to_s.tr("-", " ").capitalize

  def image(post)
    alt = [post.data.title, category(post), site.metadata.title].reject(&:empty?).join(". ")
    { "path" => card_path(post), "width" => 1200, "height" => 630, "alt" => alt }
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
