# frozen_string_literal: true

# Feed entry ids default to the post's source path (repo://...), which changes if
# the file is renamed and makes feed readers show the post again as new. Use the
# post's URL instead: it's built from the slug, so it stays put.
class Builders::FeedIds < SiteBuilder
  priority :high

  def build
    generator do
      site.collections.posts.resources.each do |post|
        post.data.id ||= post.absolute_url
      end
    end
  end
end
