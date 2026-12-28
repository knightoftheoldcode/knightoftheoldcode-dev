# frozen_string_literal: true

# Turns a block quote with one of these classes into a labeled callout:
#
#   > Check that the secret isn't empty first.
#   {: .gotcha}
class Builders::Callouts < SiteBuilder
  LABELS = { "field-note" => "Field note", "gotcha" => "Gotcha", "quest-log" => "Quest log" }.freeze

  def build
    inspect_html do |document|
      LABELS.each do |name, text|
        document.query_selector_all("blockquote.#{name}").each do |quote|
          callout = document.create_element("div", class: "callout #{name}", role: "note")
          label = document.create_element("p", class: "callout-label")
          label.content = text
          callout.add_child(label)
          quote.children.each { callout.add_child(it) }
          quote.replace(callout)
        end
      end
    end
  end
end
