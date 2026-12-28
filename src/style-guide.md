---
layout: page
title: Style guide
description: Every piece a post can use, on one page, so the checks cover them all.
sitemap: false
noindex: true
---

A working page, not linked from the menu. It shows every piece a post can use, so the accessibility checks cover each one before a post does.

## Text

Body text with **bold**, *italic*, `inline code` and [a link](<%= relative_url '/' %>).

> A plain block quote, for quoting people and documents.

1. A numbered list
2. With two steps

- A bullet list
- With two points

### A smaller heading

It sits closer to the text it belongs to.

## Callouts

> A tip, or something learned along the way.
{: .field-note}

> A trap, and how to stay out of it. It can hold `code` and [links](<%= relative_url '/about/' %>).
{: .gotcha}

> Links to the other posts in a series:
>
> 1. [Building This Site in Public](<%= relative_url '/posts/building-this-site-in-public/' %>)
{: .quest-log}

## Code

```ruby
# Roll a die, and explain the result.
class Die
  SIDES = 20

  def roll(bonus: 0)
    result = rand(1..SIDES) + bonus
    puts "You rolled #{result}" if result > 1
    result
  end
end
```
{: data-file="lib/die.rb"}

```sh
# A long line, to show that a block scrolls instead of widening the page
bundle install && npm install && bin/bridgetown deploy && npm run check:accessibility && npm run check:performance
```

```diff
- color: #000080;
+ color: var(--color-accent-text);
```

```js
const greet = async (name) => {
  const reply = await fetch(`/hello/${name}`) // no error handling on purpose
  return reply.ok ? reply.json() : null
}
```
