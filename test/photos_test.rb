# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../lib/berlinrb/photos"

class PhotosTest < Minitest::Test
  FIXTURE = File.expand_path("fixtures/photo.jpg", __dir__)

  def setup
    @root = Dir.mktmpdir
    FileUtils.mkdir_p(File.join(@root, "2"))
  end

  def teardown = FileUtils.rm_rf(@root)

  def test_reads_jpeg_dimensions
    assert_equal [30, 20], Berlinrb::Photos.dimensions(FIXTURE)
  end

  def test_truncated_jpegs_have_no_dimensions
    path = File.join(@root, "cut.jpg")
    File.binwrite(path, "\xFF\xD8\xFF\xE0\x00".b)
    assert_nil Berlinrb::Photos.dimensions(path)
  end

  def test_names_are_lowercase_slugs
    assert_equal "img-0001", Berlinrb::Photos.name_for("photos/2/IMG 0001.JPG")
  end

  def test_lists_a_meetups_photos_with_thumbnail_sizes
    FileUtils.cp(FIXTURE, File.join(@root, "2", "a.jpg"))

    assert_equal [{ "src" => "/photos/2/a.jpg", "thumb" => "/photos/2/thumbs/a.jpg", "width" => 30, "height" => 20 }],
                 Berlinrb::Photos.new(@root).for(2)
    assert_empty Berlinrb::Photos.new(@root).for(3)
  end

  def test_process_preserves_output_when_only_extension_case_changes
    skip "needs ImageMagick" unless system("command -v magick >/dev/null || command -v convert >/dev/null")
    FileUtils.cp(FIXTURE, File.join(@root, "2", "camera.JPG"))
    Berlinrb::Photos.new(@root).process
    assert_equal [30, 20], Berlinrb::Photos.dimensions(File.join(@root, "2", "camera.jpg"))
    assert File.exist?(File.join(@root, "2", "thumbs", "camera.jpg"))
  end

  def test_process_renames_strips_and_writes_thumbnails
    skip "needs ImageMagick" unless system("command -v magick >/dev/null || command -v convert >/dev/null")
    FileUtils.cp(FIXTURE, File.join(@root, "2", "IMG 1.JPG"))
    photos = Berlinrb::Photos.new(@root)

    written = photos.process

    assert_equal %w[2/img-1.jpg 2/thumbs/img-1.jpg], written.map { _1.delete_prefix("#{@root}/") }
    refute File.exist?(File.join(@root, "2", "IMG 1.JPG"))
    assert_empty photos.process, "a second run has nothing to do"
  end

  def test_process_keeps_thumbnails_older_than_their_photo
    skip "needs ImageMagick" unless system("command -v magick >/dev/null || command -v convert >/dev/null")
    FileUtils.cp(FIXTURE, File.join(@root, "2", "a.jpg"))
    photos = Berlinrb::Photos.new(@root)
    photos.process
    File.utime(Time.now, Time.now - 60, File.join(@root, "2", "thumbs", "a.jpg"))

    assert_empty photos.process, "a fresh checkout's file times are no reason to rebuild"
  end

  def test_process_rebuilds_thumbnails_of_the_wrong_shape
    skip "needs ImageMagick" unless system("command -v magick >/dev/null || command -v convert >/dev/null")
    FileUtils.mkdir_p(File.join(@root, "2", "thumbs"))
    magick = system("command -v magick >/dev/null") ? "magick" : "convert"
    system(magick, "-size", "1000x800", "xc:gray", File.join(@root, "2", "a.jpg"), exception: true)
    system(magick, "-size", "640x640", "xc:gray", File.join(@root, "2", "thumbs", "a.jpg"), exception: true)

    assert_equal [File.join(@root, "2", "thumbs", "a.jpg")], Berlinrb::Photos.new(@root).process
    assert_equal [640, 512], Berlinrb::Photos.dimensions(File.join(@root, "2", "thumbs", "a.jpg"))
  end

  def test_process_rebuilds_thumbnails_larger_than_allowed
    skip "needs ImageMagick" unless system("command -v magick >/dev/null || command -v convert >/dev/null")
    FileUtils.mkdir_p(File.join(@root, "2", "thumbs"))
    magick = system("command -v magick >/dev/null") ? "magick" : "convert"
    system(magick, "-size", "1000x800", "xc:gray", File.join(@root, "2", "a.jpg"), exception: true)
    system(magick, "-size", "641x512", "xc:gray", File.join(@root, "2", "thumbs", "a.jpg"), exception: true)

    assert_equal [File.join(@root, "2", "thumbs", "a.jpg")], Berlinrb::Photos.new(@root).process
  end
end
