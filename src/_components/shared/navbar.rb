# frozen_string_literal: true

class Shared::Navbar < Bridgetown::Component
  def initialize(metadata:, resource:)
    @metadata, @resource = metadata, resource
  end

  def home? = @resource.relative_url == "/"

  # The current page as a shell command. A page can set its own with `command` in front matter.
  def command
    return @resource.data.command if @resource.data.command

    home? ? "ls posts" : "cat #{@resource.relative_url.delete_prefix("/").chomp("/")}"
  end
end
