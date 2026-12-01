# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../lib/berlinrb/site"

class SiteTest < Minitest::Test
  SLIDES = "/slides/2/rafal-cymerys.pdf"

  def setup
    @out = Dir.mktmpdir
    @root = Dir.mktmpdir
    FileUtils.cp_r(Dir[File.join(Berlinrb::Site::ROOT, "{index.html,templates,slides,press}")], @root)
    FileUtils.mkdir_p(File.join(@root, "photos/1/thumbs"))
    %w[photos/1/a.jpg photos/1/thumbs/a.jpg].each { FileUtils.cp(File.expand_path("fixtures/photo.jpg", __dir__), File.join(@root, _1)) }
    FileUtils.mkdir_p(File.join(@root, "data/talks"))
    File.write(File.join(@root, "data/talks/abc.md"), <<~MD)
      ## Chapters

      - [0:00](https://www.youtube.com/watch?v=abc&t=0s) Intro
      - [1:30](https://www.youtube.com/watch?v=abc&t=90s) Agents
      - [3:00](https://www.youtube.com/watch?v=abc&t=180s) Questions

      ## Summary

      Carmine shows how to ship **AI** in [Ruby](https://www.ruby-lang.org).

      ### Agents [1:30](https://www.youtube.com/watch?v=abc&t=90s)

      <script>alert(1)</script>

      ## Mentioned in the talk

      - [RubyLLM](https://rubyllm.com): the gem.
    MD
    File.write(File.join(@root, "data/talks/ghi.md"), "## Summary\n\n### Straight into a part\n\n- No opening paragraph\n")
    meetups = Berlinrb::Meetups.new([
      { "number" => 1, "date" => "2026-09-08", "starts_at" => "18:30", "venue" => "ablefy", "signups_in_person" => 100, "signups_online" => 11, "about" => "<p>From Luma</p>",
        "talks" => [{ "speaker" => "Carmine Paolino", "title" => "RubyLLM 2.0: Beyond Agents", "video" => "abc" }] },
      { "number" => 2, "date" => "2026-10-13", "livestream" => "live2", "about" => "<p><strong>Rafał Cymerys</strong>, then Stephen Margheim</p>",
        "talks" => [{ "speaker" => "Stephen Margheim", "title" => "The ZARchitecture: How", "abstract" => "Code is cheap now.", "video" => "ghi" },
                    { "speaker" => "Rafal Cymerys", "title" => "Let Your Software", "video" => "def", "slides" => SLIDES }] },
      { "number" => 3, "date" => "2026-11-10", "luma" => "05tfdlpk",
        "talks" => [{ "speaker" => "Marco Roth", "title" => "Herb", "abstract" => "Templates, parsed.", "slides" => "/slides/3/marco-roth.pdf" }, { "speaker" => "Alex Adam" }] }
    ])
    @site = Berlinrb::Site.new(meetups, today: Date.new(2026, 10, 14), root: @root, out: @out)
    @site.build
  end

  def teardown = FileUtils.rm_rf([@out, @root])

  def read(path) = File.read(File.join(@out, path))

  def test_header_uses_horizontal_logos_for_both_color_schemes
    home = read("index.html")
    assert_includes home, '<img class="logo-light" src="/assets/logotype.svg" alt="Berlin.rb" width="618" height="195">'
    assert_includes home, '<img class="logo-dark" src="/assets/logotype-dark.svg" alt="Berlin.rb" width="618" height="195">'
    assert_includes home, 'aria-label="Berlin.rb home"'
    assert_includes home, 'rel="icon" href="assets/logo.svg"'
  end

  def test_every_page_applies_the_chosen_theme_before_the_stylesheet_and_offers_the_toggle_in_its_header
    pages = %w[index.html press/index.html talks/index.html meetups/1/index.html].map { [_1, read(_1)] }
    pages += %w[imprint privacy].map { [_1, @site.send(:fill, File.read(File.join(Berlinrb::Site::ROOT, _1, "index.html")), "/#{_1}/")] }
    pages.each do |name, html|
      script = html.index(%(localStorage.getItem("theme")))
      assert script, "#{name} has the theme script"
      assert_operator html.index(%(<meta name="theme-color" content="#141311")), :<, script, "#{name}: the script reads the theme-color metas"
      assert_operator script, :<, html.index(%(<link rel="stylesheet")), "#{name}: the theme applies before the first paint"
      header = html[%r{<header class="site-header">.*</header>}m]
      assert_includes header, %(Submit a talk</a><button class="theme-toggle" type="button"><span class="theme-to-dark">), name
      assert_includes header, %(<span class="visually-hidden">Light theme</span></span></button></span>), name
      refute_includes html[%r{<footer.*</footer>}m], "theme-toggle", name
    end
  end

  def test_dark_only_styles_also_follow_the_theme_toggle
    css = File.read(File.join(Berlinrb::Site::ROOT, "styles.css")).gsub(%r{/\*.*?\*/}m, "")
    rules = lambda do |text|
      text.scan(/^\s*([^{}@]+?)\s*\{([^{}]*)\}/).flat_map do |selectors, body|
        declarations = body.split(/;\s*/).map { _1.split.join(" ") }.reject(&:empty?)
        selectors.split(/,\s*/).map { [_1, declarations] }
      end
    end
    blocks = css.scan(/^@media \(prefers-color-scheme: dark\) \{\n(.*?)^\}/m).flatten
    refute_empty blocks
    forced = rules.(css.gsub(/^@media.*?^\}/m, "")).group_by(&:first).transform_values { _1.flat_map(&:last) }
    blocks.flat_map(&rules).each do |selector, declarations|
      assert selector.start_with?(%(:root:not([data-theme="light"]))), "#{selector} would ignore a chosen light theme"
      dark = selector.sub(%(:root:not([data-theme="light"])), %(:root[data-theme="dark"]))
      declarations.each do |declaration|
        assert_includes forced.fetch(dark, []), declaration, "#{dark} misses #{declaration}, so a chosen dark theme misses it"
      end
    end
  end


  def test_footers_link_to_the_discord_channel
    link = '<a href="https://discord.gg/AxPaDEcfST">Discord</a>'
    %w[index.html talks/index.html meetups/1/index.html press/index.html].each { assert_includes read(_1), link, _1 }
    organization = JSON.parse(read("index.html")[%r{<script type="application/ld\+json">(.*?)</script>}m, 1])["@graph"].first
    assert_includes organization["sameAs"], "https://discord.gg/AxPaDEcfST"
  end

  def test_builds_a_page_per_meetup_and_talk
    meetup = read("meetups/1/index.html")
    assert_includes meetup, "<h1>Berlin.rb #1</h1>"
    assert_includes meetup, %("@type": "Event")
    assert_includes meetup, "<title>Berlin.rb #1: RubyLLM 2.0</title>"
    assert_includes meetup, "<p>From Luma</p>"
    assert_includes meetup, "(100 in person, 11 online)"
    assert_includes meetup, "/talks/carmine-paolino-rubyllm-2-0-beyond-agents/"

    talk = read("talks/carmine-paolino-rubyllm-2-0-beyond-agents/index.html")
    assert_includes talk, "RubyLLM 2.0: Beyond Agents"
    assert_includes talk, "https://www.youtube.com/watch?v=abc"
    assert_includes talk, %("@type": "VideoObject")
  end

  def test_talk_pages_show_the_summary_and_play_the_recording_here
    talk = read("talks/carmine-paolino-rubyllm-2-0-beyond-agents/index.html")
    assert_includes talk, %(<div class="player" data-player="abc" data-title="RubyLLM 2.0: Beyond Agents">)
    assert_includes talk, %(<a class="video-link player-start" href="https://www.youtube.com/watch?v=abc">)
    assert_includes talk, %(<ul style="--rows: 2">)
    assert_includes talk, %(<li><a href="https://www.youtube.com/watch?v=abc&amp;t=0s">0:00</a> Intro</li>)
    assert_includes talk, %(<h3 id="agents">Agents <a class="timestamp" href="https://www.youtube.com/watch?v=abc&amp;t=90s">1:30</a><a class="section-link" href="#agents" aria-label="Link to this section: Agents">)
    assert_includes talk, %(<section class="page-section prose talk-notes" id="mentioned-in-the-talk")
    assert_includes talk, %(Written with AI</button><span id="ai-note" popover style="position-anchor: --ai-note">This summary was written with AI from the recording, then checked by Berlin.rb and Carmine Paolino.)
    assert_includes talk, "&lt;script&gt;alert(1)&lt;/script&gt;"
    refute_includes talk, "<script>alert"
  end

  def test_the_summary_opens_with_the_talk_in_short_for_search_engines
    talk = read("talks/carmine-paolino-rubyllm-2-0-beyond-agents/index.html")
    assert_includes talk, %(<meta name="description" content="Carmine shows how to ship AI in Ruby.">)
    assert_includes talk, %("description": "Carmine shows how to ship AI in Ruby.")
  end

  def test_talk_cards_without_an_abstract_describe_the_talk_from_its_summary
    card = %(<p class="talk-card-abstract">Carmine shows how to ship AI in Ruby.</p>)
    assert_includes read("talks/index.html"), card
    assert_includes read("meetups/1/index.html"), card
    assert_equal "In his own words.", @site.blurb({ "abstract" => "In his own words.", "video" => "abc" })
  end

  def test_a_summary_without_an_opening_paragraph_falls_back_to_the_abstract
    talk = read("talks/stephen-margheim-the-zarchitecture-how/index.html")
    assert_includes talk, %(<meta name="description" content="Code is cheap now.">)
    assert_includes talk, %("description": "Code is cheap now.")
  end

  def test_summary_styles_leave_other_prose_alone
    css = File.read(File.join(Berlinrb::Site::ROOT, "styles.css"))
    refute_match(/^\.prose (h3|h4|ul|li|code)\b/, css, "meetup pages use .prose for Luma's description")
    assert_includes read("talks/carmine-paolino-rubyllm-2-0-beyond-agents/index.html"), %(<section class="page-section prose talk-notes" id="summary")
  end

  def test_tips_anchor_each_note_to_its_own_pill
    tip = @site.render_tip("ai-note", "Q & A", %(<a href="/">Note</a>))
    assert_match %r{\A<span class="tip"><button type="button" popovertarget="ai-note" style="anchor-name: --ai-note"><svg [^>]+ aria-hidden="true">.+</svg>Q &amp; A</button>}, tip
    assert tip.end_with?(%(<span id="ai-note" popover style="position-anchor: --ai-note"><a href="/">Note</a></span></span>))
    assert_raises(ArgumentError) { @site.render_tip("AI note", "Label", "Note") }
  end

  def test_a_summary_replaces_the_abstract_on_the_talk_page
    talk = { "speaker" => "Carmine Paolino", "title" => "RubyLLM 2.0: Beyond Agents", "abstract" => "In his own words.", "video" => "abc" }
    Dir.mktmpdir do |out|
      Berlinrb::Site.new(Berlinrb::Meetups.new([{ "number" => 1, "date" => "2026-09-08", "talks" => [talk] }]), today: Date.new(2026, 10, 14), root: @root, out: out).build
      page = File.read(File.join(out, "talks/carmine-paolino-rubyllm-2-0-beyond-agents/index.html"))
      refute_includes page, "About the talk"
      refute_includes page, "<p>In his own words.</p>"
      assert_includes File.read(File.join(out, "talks/carmine-paolino-rubyllm-2-0-beyond-agents.md")), "## About the talk\n\nIn his own words."
    end
    # Without an opening paragraph to describe the talk, the abstract stays.
    assert_includes read("talks/stephen-margheim-the-zarchitecture-how/index.html"), %(<h2 id="abstract-title">About the talk</h2>)
    assert_includes read("talks/marco-roth-herb/index.html"), %(<h2 id="abstract-title">About the talk</h2>)
  end

  def test_every_heading_in_a_summary_links_to_itself_with_an_id_of_its_own
    File.write(File.join(@root, "data/talks/xyz.md"), <<~MD)
      ## Summary

      ### Takeaways [1:00](https://www.youtube.com/watch?v=xyz&t=60s)

      #### Ruby & **Rails** with `map` [1:30](https://www.youtube.com/watch?v=xyz&t=90s)

      ### Takeaways

      ### Summary

      ### 🚀

      ## Background

      - **Not a heading.** Text.
    MD
    headings = @site.summary_sections({ "video" => "xyz" }).flat_map { _1["html"].scan(%r{<(h[34]) id="([^"]+)">(.*?)</\1>}) }
    assert_equal %w[takeaways ruby-rails-with-map takeaways-2 summary-2 section], headings.map { _2 }
    assert_includes headings[1][2], %(<a class="timestamp" href="https://www.youtube.com/watch?v=xyz&amp;t=90s">1:30</a><a class="section-link" href="#ruby-rails-with-map" aria-label="Link to this section: Ruby &amp; Rails with map">)
    headings.each { |_, id, inner| assert_equal 1, inner.scan(%(href="##{id}")).size, id }
  end

  def test_recorded_talks_without_a_summary_only_gain_the_player
    talk = read("talks/rafal-cymerys-let-your-software/index.html")
    assert_includes talk, %(data-player="def")
    refute_includes talk, %(class="page-section chapters")
    refute_includes talk, "ai-note"
    assert_includes talk, %(<meta name="description" content="Let Your Software, a talk by Rafal Cymerys at Berlin.rb #2.">)
  end

  def test_upcoming_talks_show_with_or_without_a_title
    upcoming = read("meetups/3/index.html")
    assert_includes upcoming, "Herb"
    assert_includes upcoming, "<h3>Alex Adam</h3>"
    assert_includes upcoming, "Talk to be announced"
    assert_includes upcoming, "https://luma.com/05tfdlpk"
    assert File.exist?(File.join(@out, "talks/marco-roth-herb/index.html"))
    refute Dir.exist?(File.join(@out, "talks/alex-adam"))
  end

  def test_home_lists_upcoming_and_past_meetups
    home = read("index.html")
    upcoming = home[/next-meetup:start.*next-meetup:end/m]
    past = home[/past-meetups:start.*past-meetups:end/m]
    assert_includes upcoming, "/meetups/3/"
    assert_includes upcoming, "<strong>Marco Roth</strong>: Herb"
    assert_includes upcoming, "<strong>Alex Adam</strong>, talk to be announced"
    assert_includes past, "/meetups/1/"
    assert_includes past, "111 signups"
    assert_includes past, "RubyLLM 2.0 (Carmine Paolino)"
    refute_includes past, "/meetups/3/"
  end

  def test_meetup_photos_appear_on_the_meetup_and_photos_pages
    assert_includes read("meetups/1/index.html"), %(<a href="/photos/1/a.jpg"><img src="/photos/1/thumbs/a.jpg")
    assert_includes read("photos/index.html"), "/photos/1/thumbs/a.jpg"
    assert File.exist?(File.join(@out, "photos/1/a.jpg"))
    refute_includes read("meetups/3/index.html"), %(class="gallery")
  end

  def test_talks_follow_the_order_of_the_luma_description
    assert_equal ["Rafal Cymerys", "Stephen Margheim"], @site.talks_for(@site.meetups.find { _1["number"] == 2 }).map { _1["speaker"] }
  end

  def test_talk_pages_open_with_the_meetup_and_date_on_one_line
    hero = read("talks/rafal-cymerys-let-your-software/index.html")[/<section class="page-hero">.*?<\/section>/m]
    assert_includes hero, %(<p class="eyebrow"><span><a href="/meetups/2/">Berlin.rb #2</a>, <time datetime="2026-10-13">)
    refute_includes hero, %(class="back")
  end

  def test_talk_slides_are_published_and_linked
    assert File.exist?(File.join(@out, SLIDES))
    page = read("talks/rafal-cymerys-let-your-software/index.html")
    assert_includes page, %(<p class="player-links"><a href="#{SLIDES}">Slides</a></p>)
    refute_includes page, "See the slides"
  end

  def test_talk_slides_without_a_recording_are_linked_from_the_note
    page = read("talks/marco-roth-herb/index.html")
    assert_includes page, %(<a href="/slides/3/marco-roth.pdf">See the slides</a>. Want to speak too?)
    refute_includes page, "player-links"
  end

  def test_get_involved_offers_dates_with_their_free_stage_time
    page = read("get-involved/index.html")
    assert_includes page, %(name="dates[]" value="2026-11-10" disabled)
    assert_includes page, "Full"
    assert_includes page, %(action="https://api.berlinrb.org/talks")
    assert_includes read("meetups/index.html"), "/meetups/1/"
    assert_includes read("index.html"), %(<header class="site-header">)
  end

  def test_upcoming_meetups_carry_live_hooks
    upcoming = read("meetups/3/index.html")
    assert_includes upcoming, %(data-live-stats="2026-11-10")
    assert_includes upcoming, %(data-live-start="2026-11-10T18:30:00+01:00")
    assert_includes upcoming, %(<meta name="berlinrb-api" content="https://api.berlinrb.org">)
    refute_includes upcoming, "Speak at this meetup", "#3 is full"
    refute_includes read("meetups/1/index.html"), "data-live-stats"
  end

  def test_talks_page_features_the_latest_recording_and_thanks_hosts
    talks = read("talks/index.html")
    assert_includes talks, %(class="featured-talk")
    assert_includes talks, %(data-kind="talk")
    meetup = read("meetups/1/index.html")
    assert_includes meetup, "<dt>Recorded talks</dt>"
  end

  def test_talk_cards_open_the_talk_page_instead_of_youtube
    link = %(<a class="card-link" href="/talks/carmine-paolino-rubyllm-2-0-beyond-agents/">)
    featured = read("talks/index.html")[%r{<section class="featured-talk".*?</section>}m]
    assert_includes featured, %(<a class="card-link" href="/talks/rafal-cymerys-let-your-software/">)
    refute_includes featured, "youtube.com"
    { "talks/index.html" => link, "meetups/1/index.html" => link,
      "index.html" => %(<a class="card-link" href="/talks/stephen-margheim-the-zarchitecture-how/">) }.each do |path, card|
      page = read(path)
      assert page.include?(card), "#{path} links the card to the talk page"
      assert page.include?(%(<span class="card-arrow"><svg)), "#{path} shows the card arrow"
      cards = page.scan(%r{<article class="talk-card">.*?</article>|<section class="featured-talk".*?</section>|<ul class="latest-talks-list">.*?</ul>}m)
      refute_empty cards, path
      cards.each { refute_includes _1, "video-link", "#{path} cards have no play button" }
    end
    refute_includes read("meetups/3/index.html")[/<h3>Alex Adam<\/h3>.*?<\/article>/m], "card-arrow"
  end

  def test_livestream_cards_say_they_leave_for_youtube
    card = read("talks/index.html")[%r{<li data-kind="livestream">.*?</li>}m]
    assert_includes card, %(<a class="card-link" href="https://www.youtube.com/watch?v=live2">)
    assert_includes card, %(d="M5.22 14.78) # arrow-up-right
  end

  def test_talks_and_meetups_have_markdown_versions_for_agents
    talk = read("talks/carmine-paolino-rubyllm-2-0-beyond-agents.md")
    assert talk.start_with?("# RubyLLM 2.0: Beyond Agents\n")
    assert_includes talk, "given at [Berlin.rb #1](https://berlinrb.org/meetups/1.md)"
    assert_includes talk, "- Recording: https://www.youtube.com/watch?v=abc"
    assert_includes talk, "Carmine shows how to ship **AI** in [Ruby](https://www.ruby-lang.org)."
    assert_includes talk, "written with AI from the recording"
    assert_includes read("talks/rafal-cymerys-let-your-software.md"), "- Slides: https://berlinrb.org#{SLIDES}"
    assert_includes read("meetups/2.md"), "- [Let Your Software](https://berlinrb.org/talks/rafal-cymerys-let-your-software.md) by Rafal Cymerys"
    page = read("talks/carmine-paolino-rubyllm-2-0-beyond-agents/index.html")
    assert_includes page, %(<link rel="alternate" type="text/markdown" href="https://berlinrb.org/talks/carmine-paolino-rubyllm-2-0-beyond-agents.md">)
    assert_includes page, %(data-copy-markdown="/talks/carmine-paolino-rubyllm-2-0-beyond-agents.md")
  end

  def test_llms_txt_maps_the_markdown_versions
    llms = read("llms.txt")
    assert llms.start_with?("# Berlin.rb\n\n> ")
    assert_includes llms, "- [RubyLLM 2.0: Beyond Agents](https://berlinrb.org/talks/carmine-paolino-rubyllm-2-0-beyond-agents.md): by Carmine Paolino, Berlin.rb #1, 8 Sep 2026, recorded"
    assert_includes llms, "- [Berlin.rb #1](https://berlinrb.org/meetups/1.md): 8 Sep 2026, ablefy"
    assert_operator llms.index("Let Your Software"), :<, llms.index("RubyLLM 2.0")
    full = read("llms-full.txt")
    assert_includes full, "Carmine shows how to ship **AI**"
    assert_includes full, "# Berlin.rb #3"
  end

  def test_publishes_the_indexnow_key
    Berlinrb::Site.new(Berlinrb::Meetups.new([]), out: @out).build
    key = "0b4dad3050cd21cfba8b10d8d447abac"
    assert_equal key, File.read(File.join(@out, "#{key}.txt")).strip
  end

  def test_robots_txt_welcomes_ai_agents
    robots = File.read(File.join(Berlinrb::Site::ROOT, "robots.txt"))
    assert_includes robots, "Content-Signal: search=yes, ai-input=yes, ai-train=yes"
    assert_includes robots, "https://berlinrb.org/llms.txt"
  end

  def test_sitemap_lists_generated_pages
    sitemap = read("sitemap.xml")
    assert_includes sitemap, "https://berlinrb.org/meetups/1/"
    assert_includes sitemap, "https://berlinrb.org/talks/carmine-paolino-rubyllm-2-0-beyond-agents/"
  end

  def test_sitemap_dates_pages_by_their_data_and_templates_to_the_second
    commit = lambda do |path, time|
      FileUtils.mkdir_p(File.dirname(File.join(@root, path)))
      File.write(File.join(@root, path), time)
      env = { "GIT_AUTHOR_DATE" => time, "GIT_COMMITTER_DATE" => time, "GIT_AUTHOR_NAME" => "t", "GIT_AUTHOR_EMAIL" => "t@example.com",
              "GIT_COMMITTER_NAME" => "t", "GIT_COMMITTER_EMAIL" => "t@example.com" }
      [%w[init -q], ["add", path], %w[-c commit.gpgsign=false commit -q -m change]].each do |args|
        assert system(env, "git", "-C", @root, *args, out: File::NULL, err: File::NULL), "git #{args.first}"
      end
    end
    commit.("data/meetups.yml", "2026-11-13T17:36:58+01:00")
    commit.("templates/talk.html.erb", "2026-11-13T22:40:38+01:00")
    @site.build

    assert_includes read("sitemap.xml"), "<loc>https://berlinrb.org/meetups/1/</loc><lastmod>2026-11-13T21:40:38Z</lastmod>"
  end
  def test_titles_and_descriptions_fit_search_results
    long = "word " * 50
    snippet = @site.snippet(long)
    assert_operator snippet.length, :<=, 160
    assert snippet.end_with?("word…")
    assert_equal "Short enough.", @site.snippet("Short  enough.")

    meetups = Berlinrb::Meetups.new([
      { "number" => 4, "date" => "2026-12-08", "about" => "<p>Luma</p>",
        "talks" => [{ "speaker" => "Rafał Cymerys", "title" => "Let Your Software Write Its Own Code: Runtime Code Generation in Production", "video" => "def" },
                    { "speaker" => "Stephen Margheim", "title" => "The ZARchitecture and why we evolved a fintech for AI-driven development", "abstract" => long }] }
    ])
    Berlinrb::Site.new(meetups, today: Date.new(2026, 12, 9), root: @root, out: @out).build
    meetup = read("meetups/4/index.html")
    assert_includes meetup, "<title>Berlin.rb #4: Rafał Cymerys, Stephen Margheim</title>"
    assert_operator meetup[/<meta name="description" content="([^"]*)"/, 1].length, :<=, 160
    talk = read("talks/rafal-cymerys-let-your-software-write-its-own-code-runtime-code-generation-in-production/index.html")
    assert_includes talk, "<title>Let Your Software Write Its Own Code · Rafał Cymerys · Berlin.rb</title>"
    talk = read("talks/stephen-margheim-the-zarchitecture-and-why-we-evolved-a-fintech-for-ai-driven-development/index.html")
    assert_operator talk[/<meta name="description" content="([^"]*)"/, 1].length, :<=, 160
  end

  def test_events_name_their_organizer_and_speakers
    graph = JSON.parse(read("meetups/2/index.html")[%r{<script type="application/ld\+json">(.*?)</script>}m, 1])["@graph"]
    event = graph.find { _1["@type"] == "Event" }
    assert_equal({ "@type" => "Organization", "@id" => "https://berlinrb.org/#organization", "name" => "Berlin.rb", "url" => "https://berlinrb.org/" }, event["organizer"])
    assert_equal ["Rafal Cymerys", "Stephen Margheim"], event["performer"].map { _1["name"] }.sort
    crumbs = graph.find { _1["@type"] == "BreadcrumbList" }["itemListElement"]
    assert_equal "https://berlinrb.org/meetups/", crumbs[1]["item"]
  end

  def test_list_pages_say_what_they_list_in_their_titles
    assert_includes read("index.html"), "<title>Berlin.rb &middot; Ruby and Rails Meetup for the Berlin Ruby Community</title>"
    assert_includes read("meetups/index.html"), "<title>Ruby Meetups in Berlin · Berlin.rb</title>"
    assert_includes read("talks/index.html"), "<title>Ruby and Rails Talks with Recordings · Berlin.rb</title>"
  end
end
