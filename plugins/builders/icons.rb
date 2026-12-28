# frozen_string_literal: true

# Copies the site icons out of brand/mark into the root of the build, so the brand folder
# stays their only source.
class Builders::Icons < SiteBuilder
  FILES = %w[favicon.ico favicon.svg apple-touch-icon.png].freeze

  def build
    hook :site, :post_write do |site|
      FileUtils.cp FILES.map { site.in_root_dir("brand/mark", it) }, site.config.destination
    end
  end
end
