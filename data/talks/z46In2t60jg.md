## Chapters

- [0:00](https://www.youtube.com/watch?v=z46In2t60jg&t=0s) Herb, and reactive views without a rewrite
- [0:56](https://www.youtube.com/watch?v=z46In2t60jg&t=56s) The goal: an ERB view that updates itself
- [1:29](https://www.youtube.com/watch?v=z46In2t60jg&t=89s) How Herb got here
- [3:02](https://www.youtube.com/watch?v=z46In2t60jg&t=182s) Herb's engine ships with Rails 8.2
- [3:40](https://www.youtube.com/watch?v=z46In2t60jg&t=220s) GitHub, Shopify and the community
- [6:14](https://www.youtube.com/watch?v=z46In2t60jg&t=374s) One toolchain for the HTML and the Ruby
- [7:38](https://www.youtube.com/watch?v=z46In2t60jg&t=458s) ReActionView 0.6
- [9:16](https://www.youtube.com/watch?v=z46In2t60jg&t=556s) Slots: where the dynamic values go
- [13:16](https://www.youtube.com/watch?v=z46In2t60jg&t=796s) Demo: a refresh without JavaScript
- [15:43](https://www.youtube.com/watch?v=z46In2t60jg&t=943s) State in the browser, written in ERB
- [18:20](https://www.youtube.com/watch?v=z46In2t60jg&t=1100s) Two-way bindings
- [20:04](https://www.youtube.com/watch?v=z46In2t60jg&t=1204s) No transpiling, no WebAssembly
- [22:02](https://www.youtube.com/watch?v=z46In2t60jg&t=1322s) Falling back to the server
- [24:14](https://www.youtube.com/watch?v=z46In2t60jg&t=1454s) Async and lazy blocks
- [25:38](https://www.youtube.com/watch?v=z46In2t60jg&t=1538s) Demo: a music player in a few lines of ERB
- [26:22](https://www.youtube.com/watch?v=z46In2t60jg&t=1582s) Next: updates pushed from the server
- [28:25](https://www.youtube.com/watch?v=z46In2t60jg&t=1705s) Outlook: navigation, scoped CSS and JavaScript, components
- [35:59](https://www.youtube.com/watch?v=z46In2t60jg&t=2159s) Haml and Slim, through Herbst
- [38:11](https://www.youtube.com/watch?v=z46In2t60jg&t=2291s) Why the full stack matters
- [39:49](https://www.youtube.com/watch?v=z46In2t60jg&t=2389s) Questions from the audience

## Summary

Marco Roth shows how ReActionView makes your existing Rails views reactive, without rewriting them. It builds on Herb, Marco's HTML+ERB toolchain, whose engine Rails 8.2 ships by default. Because Herb understands both the HTML and the Ruby in a template, its compiler marks every dynamic part as a slot, so later requests get small JSON updates instead of whole pages. State declared in ERB and two-way bindings run in the browser without custom JavaScript, Turbo Frames or WebAssembly, calling the server only for what the browser can't compute. Async and lazy blocks load slow parts after the first render. Marco closes with plans for server-pushed updates, scoped CSS and JavaScript, and components, and shows Herbst for Haml and Slim.

### The goal [0:00](https://www.youtube.com/watch?v=z46In2t60jg&t=0s)

Marco is a software engineer and open source contributor who has spent the last few years on developer tooling and developer experience, mostly around Herb. The question behind this talk: what becomes possible if the tools already know what a Rails view does, and can make it reactive without a rewrite? You'd get more interactive, more dynamic applications without touching JavaScript, let alone React.

The starting point is a plain ERB view with a conditional that shows some details. Marco adds a herb state, and a `data-herb-set` attribute on a button that sets it to a new value. Whenever the value changes, the view reflects it and updates itself. [0:56](https://www.youtube.com/watch?v=z46In2t60jg&t=56s)

### How Herb got here [1:29](https://www.youtube.com/watch?v=z46In2t60jg&t=89s)

Almost a year ago, in a keynote at the San Francisco Ruby Conference, Marco described the idea and the path to it in theory. Now it is almost there. Herb was first released at RubyKaigi, as a toolkit to parse your files. At RailsConf the same year came a linter, a formatter and a language server built on it, for your CI and your editor. At Rails World last year came the Herb Engine, which compiles and renders HTML+ERB views, and that talk goes into how Herb compiles views internally. The SF Ruby keynote came after that. Earlier this year Marco showed reactivity at RubyKaigi, and at Rails World this year released all of it.

#### Herb's engine ships with Rails 8.2 [3:02](https://www.youtube.com/watch?v=z46In2t60jg&t=182s)

Rails 8.2, the next release, makes the Herb engine the default. Apps that adopt the 8.2 defaults will use the Herb parser and engine for HTML+ERB. Erubi, the engine Rails has used for many years, stays for every other kind of ERB, such as JSON or YAML templates.

#### Who uses it [3:40](https://www.youtube.com/watch?v=z46In2t60jg&t=220s)

Community adoption has grown massively, Marco says, and people keep contributing back. Big companies, open source projects and open source applications build on Herb. Because many of them are open source, Marco can read their code, optimise for it, run it, and help them adopt the tools. Other tools, such as RuboCop or Ruby LSP, can build on the same foundation. GitHub adopted Herb for its own platform, where, Marco says, CI now validates all the view files in its monolith on every commit, over ten thousand of them. Shopify, which used its better-html gem to make HTML rendering safe, has deprecated that gem in favour of Herb. To Marco, both are signs that this is needed, and worth the effort. [5:09](https://www.youtube.com/watch?v=z46In2t60jg&t=309s)

### One toolchain for the HTML and the Ruby [6:14](https://www.youtube.com/watch?v=z46In2t60jg&t=374s)

Marco describes Herb as a templating language like Haml or Slim, but one designed for the HTML+ERB you already have. If you've been using ERB, it all just works. Earlier tools looked only at the Ruby or only at the HTML in a template. Herb understands both and how they interleave, which allows more advanced tooling. With Rails 8.2, every app ships the same foundation, and that is the big win: because Herb's compiler has a structural understanding of your views, it can power something like ReActionView.

### ReActionView 0.6 [7:38](https://www.youtube.com/watch?v=z46In2t60jg&t=458s)

ReActionView 0.6 came out at Rails World. It follows the same pattern as Herb: you don't change anything about your views, you add it to your application and get reactivity more or less for free. You have all written reactive templates already, Marco says, by writing HTML+ERB. The aim is to offer what single-page frameworks such as React, Svelte or Vue offer, in a way that feels like the Rails way, without buying into those frameworks. Of the six adoption levels Marco has talked about, this release brings levels four and five: reactive ERB views, and a compiler that prepares your views so they can also render on the client. [8:39](https://www.youtube.com/watch?v=z46In2t60jg&t=519s)

### Slots: where the dynamic values go [9:16](https://www.youtube.com/watch?v=z46In2t60jg&t=556s)

Every place a template outputs something, every bit of ERB interpolation, is a slot: a place where a dynamic value can go. Herb also sees structure, such as a loop over a collection that renders a block for each item. From one view, the compiler prepares two versions. The first renders the whole HTML on the first request. The second answers any later request with an optimised format: only JSON payloads with the new values for the slots, without re-rendering the whole page for every small interaction.

Once the browser has the HTML, it can't tell which parts came from a dynamic value and which were static. So the compiler adds annotations, HTML comments around each slot, and wraps each template in a region that says which file it came from. Client and server then share the same idea of where the dynamic values are. New values can arrive over WebSockets, a fetch or server-sent events, and the client runtime updates just those parts. None of this needs DOM morphing, Turbo Frames or even Turbo. [11:23](https://www.youtube.com/watch?v=z46In2t60jg&t=683s)

#### Demo: a refresh without JavaScript [13:16](https://www.youtube.com/watch?v=z46In2t60jg&t=796s)

A view shows the current time, and a button with `data-herb-action` refreshes it. Clicking it re-requests the current page and updates the values; a blue outline from the Herb DevTools shows what changed, since the refresh is often too fast to see. Behind the scenes it's a GET to the same URL, with an Accept header asking for the herb slots format. The controller is empty. Rails responds with HTML by default, but with the ReActionView gem it also responds to the slots format: a JSON payload naming the template, its version as a hash, and the new value for each slot. [14:06](https://www.youtube.com/watch?v=z46In2t60jg&t=846s)

### State in the browser, written in ERB [15:43](https://www.youtube.com/watch?v=z46In2t60jg&t=943s)

Not every UI interaction should need a server round trip, Marco believes, especially just to show, hide or toggle something. Usually you'd write a Stimulus controller for that, and then rebuild the view's rendering logic inside it, so the logic ends up duplicated and scattered. What if it could all stay in ERB?

That's what herb state is for. A declaration at the top of the view follows the same syntax as strict locals in partials, and the state it declares is available in the view like a local. A button's `data-herb-set` attribute, with a syntax like Stimulus's, sets the state when clicked, and the conditional that reads the same name updates. You declare what you want, and the view knows the rest. `data-herb-toggle` is a shortcut for flipping a value back and forth. [17:02](https://www.youtube.com/watch?v=z46In2t60jg&t=1022s)

#### Two-way bindings [18:20](https://www.youtube.com/watch?v=z46In2t60jg&t=1100s)

Because Herb analyses the template, it can see an input tag whose value attribute is nothing but an ERB value. If that value is a state, the input binds to it both ways: typing updates the state, and changing the state updates the input. A counter that shows the length of a message then updates as you type, all on the client.

### No transpiling, no WebAssembly [20:04](https://www.youtube.com/watch?v=z46In2t60jg&t=1204s)

This works from the compiler's understanding of the view and the slot updates. It needs no custom JavaScript, and no translating Ruby to JavaScript: even if all your Ruby could be translated, a SQL query or a backend service still belongs on the server. It also needs no WebAssembly. Running Ruby in the browser that way means downloading a runtime of about 200 megabytes, which is heavy for a basic update. ReActionView reads the locals and herb states in your templates, and wires them into its reactivity model.

#### Falling back to the server [22:02](https://www.youtube.com/watch?v=z46In2t60jg&t=1322s)

Anything the compiler can't turn into a herb state becomes a network call. In Marco's example, a search box binds to a `q` state. A conditional calling `present?` on it runs in the browser, but a count of matching topics depends on the database. The compiler knows that count depends on `q`, so when `q` changes, it re-requests the page in the background, debounced, and updates that one value. Client and server both know when to talk and what the data looks like, without Turbo Frames, Turbo Streams, Stimulus, or a new route that exposes just one frame.

### Async and lazy blocks [24:14](https://www.youtube.com/watch?v=z46In2t60jg&t=1454s)

For something slow in a view, you wrap it in an `Async` tag, with an uppercase A, and give it a fallback. The first render shows the fallback, and the browser then asks the server for the slow part in the background. `Lazy` does the same, but only once the block comes close to the viewport. You open the page, see a skeleton, and the content appears.

The final demo is a music player: click an artwork and its contents load behind a skeleton, tracks play and pause, and a player below can be closed. All of it is a few lines of ERB, with no JavaScript or framework, which shows how far this goes without adopting a full client-side framework. [25:38](https://www.youtube.com/watch?v=z46In2t60jg&t=1538s)

### Next: updates pushed from the server [26:22](https://www.youtube.com/watch?v=z46In2t60jg&t=1582s)

So far this is client-initiated reactivity, for a single user: someone clicks, and the server responds. In a modern application, other people work on the same resources, so the server should push updates over WebSockets or server-sent events, for example from a background job. That isn't built yet, though the foundations are there. The idea is to bind a herb state to a resource, so that updating an Active Record instance broadcasts the change to every view showing it. The goal is to keep it declarative, reactive and implicit. A lot is possible in pure ERB, and for more there's a JavaScript API under the hood. To start, add the ReActionView gem and run its generator. [28:08](https://www.youtube.com/watch?v=z46In2t60jg&t=1688s)

### Outlook [28:25](https://www.youtube.com/watch?v=z46In2t60jg&t=1705s)

- **Client navigation.** Turbo Drive fetches a page and swaps the body. With placeholders, async and lazy blocks, a click could show the skeletons instantly and then fetch the content in the slots format. That's the last thing you need Turbo for, Marco says, and if it can be replaced, there's no reason left to rely on Turbo.
- **Scoped CSS.** Inspired by Vue, a style tag with a scoped attribute inside a view adds a scope selector to its rules and the template, so the styles don't leak into the rest of the app. Ruby bindings for Lightning CSS, a CSS toolchain written in Rust, make this possible. [29:20](https://www.youtube.com/watch?v=z46In2t60jg&t=1760s)
- **Scoped scripts.** JavaScript inside a template could reach elements marked as targets, and, like in Svelte, any `let` would be a state and any function callable from a `data-herb-action`. Nobody has to adopt this, but you could start simple and still build something more ambitious when you need to. Marco feels the Hotwire stack lacks that escape hatch today. The script could also live in its own file next to the view, with imports bundled through Ruby bindings for Oxc and Rolldown, the Rust tools behind Vite, so no Node needs to be installed. [30:24](https://www.youtube.com/watch?v=z46In2t60jg&t=1824s)
- **Herb components.** Custom tags that pass attributes and properties to Ruby components, something like ViewComponent. Gems could ship styles, behaviour and bundling, and an app would bundle only what it uses. A bridge could render existing React components from ERB with their props, which would give Rails a more or less official way to integrate React. [32:43](https://www.youtube.com/watch?v=z46In2t60jg&t=1963s)
- **Presence tracking.** A primitive that exposes everyone looking at a document as a viewers local, like the avatars in Google Docs, perhaps plugged into AnyCable, or into yrby, JP Camara's newer collaborative text editor for Rails. [34:26](https://www.youtube.com/watch?v=z46In2t60jg&t=2066s)

Marco can't do all of this alone, and asks anyone who needs these solutions, or wants to help steer the direction, to get in touch.

### Haml and Slim, through Herbst [35:59](https://www.youtube.com/watch?v=z46In2t60jg&t=2159s)

A question Marco gets asked a lot: what about apps written in Haml or Slim? People don't want to migrate them by hand, and fear an agent would not get it quite right. Herbst, the Herb Syntax Tree (and German for autumn), is a unified syntax tree for templating languages. All of Herb's tools, the engine, the linter, the formatter and the rest, are built on it. The official Haml and Slim parsers, with a small translation layer, map templates into the same tree. You can turn Haml into ERB once with the CLI and commit the result, or keep your Haml and Slim files and translate them on the fly while rendering, which makes them work with ReActionView too.

### Why the full stack matters [38:11](https://www.youtube.com/watch?v=z46In2t60jg&t=2291s)

Marco is happy with how Herb and ReActionView have been received, and sees them as a good first step towards a solid answer for what the front end of a Rails application should look like. Being full stack is what makes Rails special and powerful, Marco says, and abandoning that would lose the benefits of a full-stack framework. Marco thanked everyone who has helped, and the GitHub sponsors who support the work.

### Takeaways [38:11](https://www.youtube.com/watch?v=z46In2t60jg&t=2291s)

- You've been writing reactive templates all along. ReActionView makes your existing HTML+ERB views reactive without a rewrite.
- Herb understands both the HTML and the Ruby in a template, and with Rails 8.2 every app has it.
- Slots let the server send small JSON updates instead of re-rendering whole pages.
- Herb state and bindings keep UI logic in ERB instead of a Stimulus controller.
- The compiler decides what runs in the browser and what needs the server.
- Herbst brings Haml and Slim templates to the same tools.

### From the Q&A [39:49](https://www.youtube.com/watch?v=z46In2t60jg&t=2389s)

- **Is this an alternative to Turbo and Hotwire, or does it run alongside them?** It's designed to run side by side: it knows about Turbo and Stimulus and is compatible with both. But with a compiler that knows exactly what needs to happen, there might not be a need for Turbo and Stimulus anymore. It depends on how far you want to lean into this stack, and Marco expects that eventually you won't need them. [40:27](https://www.youtube.com/watch?v=z46In2t60jg&t=2427s)
- **How do the scoped CSS and JavaScript get compiled?** When you deploy, it goes through all the view files, extracts the snippets, and bundles them into one CSS and one JavaScript file. Splitting them into chunks may come later. [41:41](https://www.youtube.com/watch?v=z46In2t60jg&t=2501s)
- **What is debugging like, with so much happening behind the scenes?** The Herb DevTools in the browser show where the slots are, and every update and refresh. In the editor, hovering over a herb state or a slot shows what Herb saw in the template, such as whether it runs on the client or the server. Lint rules help find the right shape for each use case. [42:52](https://www.youtube.com/watch?v=z46In2t60jg&t=2572s)

## Background

Short explanations of ideas the talk builds on, written by Berlin.rb.

- **ERB.** Embedded Ruby, the templating format Rails uses by default: text, usually HTML, with Ruby code in `<% %>` and `<%= %>` tags. An ERB engine compiles a template into Ruby code that builds the output string. [0:56](https://www.youtube.com/watch?v=z46In2t60jg&t=56s)
- **Syntax tree.** The structure a parser builds from source code, with a node for each element, tag, attribute or Ruby expression. Linters, formatters and compilers work on the tree rather than on raw text. [36:24](https://www.youtube.com/watch?v=z46In2t60jg&t=2184s)
- **Language server.** A program that gives editors features such as diagnostics, hover information and formatting over the Language Server Protocol, so one implementation works in many editors. [2:11](https://www.youtube.com/watch?v=z46In2t60jg&t=131s)
- **Fine-grained reactivity.** Instead of re-rendering a whole page or component when data changes, a framework tracks which parts of the output depend on which values, and updates only those. Svelte and SolidJS work this way. [9:20](https://www.youtube.com/watch?v=z46In2t60jg&t=560s)
- **DOM morphing.** Turbo can render a new version of a page on the server and then morph the current page into it, changing only the elements that differ. ReActionView avoids it, because the compiler marks where the dynamic values are. [12:57](https://www.youtube.com/watch?v=z46In2t60jg&t=777s)
- **Strict locals.** A magic comment at the top of a Rails partial that declares which locals it accepts, and their defaults. Herb state declarations borrow its syntax. [17:02](https://www.youtube.com/watch?v=z46In2t60jg&t=1022s)
- **Server-sent events.** A browser API for receiving a stream of updates from the server over a plain HTTP connection, a simpler one-way alternative to WebSockets. [26:52](https://www.youtube.com/watch?v=z46In2t60jg&t=1612s)

## Mentioned in the talk

- [Herb](https://herb-tools.dev): Marco's HTML+ERB parser, linter, formatter, language server and engine.
- [ReActionView](https://reactionview.dev): the gem that makes HTML+ERB views reactive.
- [ReActionView demos](https://demo.reactionview.dev): the demos from the talk, including the music player.
- [Introducing ReActionView](https://www.youtube.com/watch?v=su8CJeVRYps): Marco's Rails World 2025 talk on Herb's internals and engine.
- [Herb in Rails](https://github.com/rails/rails/pull/58721): the Rails pull request that compiles HTML+ERB through Herb by default in 8.2.
- [Herbst](https://github.com/marcoroth/herbst): the Herb Syntax Tree, which brings Haml and Slim templates to Herb's tools.
- [Erubi](https://github.com/jeremyevans/erubi): the ERB engine Rails has used so far.
- [better-html](https://github.com/Shopify/better-html): Shopify's gem for safer HTML in ERB, deprecated in favour of Herb.
- [RuboCop](https://rubocop.org) and [Ruby LSP](https://shopify.github.io/ruby-lsp/): Ruby tools that can build on Herb.
- [Herb DevTools](https://herb-tools.dev/projects/dev-tools): the browser tools that outline slots, updates and refreshes.
- [Hotwire](https://hotwired.dev): the Turbo and Stimulus stack ReActionView runs alongside.
- [Strict locals](https://guides.rubyonrails.org/action_view_overview.html#strict-locals): the Rails partial syntax herb state declarations follow.
- [Lightning CSS](https://lightningcss.dev): the Rust CSS toolchain behind scoped CSS, with [Ruby bindings](https://github.com/marcoroth/lightningcss-ruby) by Marco.
- [Oxc](https://oxc.rs) and [Rolldown](https://rolldown.rs): the Rust JavaScript tools behind Vite, with Ruby bindings for [Oxc](https://github.com/marcoroth/oxc-ruby) and [Rolldown](https://github.com/marcoroth/rolldown-ruby) by Marco.
- [ViewComponent](https://viewcomponent.org): the component framework Herb components resemble.
- [AnyCable](https://anycable.io): a real-time server for Rails that presence tracking could plug into.
- [yrby](https://github.com/jpcamara/yrby): JP Camara's Yjs-backed collaborative editing for Rails, over Action Cable or AnyCable.
- [Haml](https://haml.info) and [Slim](https://slim-template.github.io): the templating languages Herbst supports.
- [Marco on GitHub Sponsors](https://github.com/sponsors/marcoroth): to support the work on Herb and ReActionView.
