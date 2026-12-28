# frozen_string_literal: true

# Puts a bar on every highlighted code block, showing its file name or its language.
# The copy button goes in the bar too (frontend/javascript/copy-code.js). Name the file
# with a line right after the block:
#
#   {: data-file="config/initializers.rb"}
class Builders::CodeBlocks < SiteBuilder
  def build
    inspect_html do |document|
      document.query_selector_all("div.highlighter-rouge").each do |block|
        block.add_class("code-block")
        # Long lines scroll sideways, and the keyboard needs a way in to scroll them.
        block.query_selector("pre")["tabindex"] = "0"

        bar = document.create_element("div", class: "code-bar")
        name = document.create_element("span", class: "code-name")
        name.content = block["data-file"] || block["class"][%r{language-(\S+)}, 1]
        bar.add_child(name)
        block.prepend_child(bar)
      end
    end
  end
end
