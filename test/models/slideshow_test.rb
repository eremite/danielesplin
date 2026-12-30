require 'test_helper'

class SlideshowTest < ActiveSupport::TestCase

  test 'forward_url' do
    assert_equal 'ss/1/1', Slideshow.new(id: 1, photo_ids: [1, 2], index: 0).forward_url
    assert_equal 'ss', Slideshow.new(id: 1, photo_ids: [1, 2], index: 1).forward_url
    assert_nil Slideshow.new(year: 2020, id: 1, photo_ids: [1, 2], index: 1).forward_url
  end

  test 'photo' do
    assert_not_nil Slideshow.new(photo_ids: [photos(:base).id], index: 0).photo
  end

  test 'autoforward_seconds' do
    assert_equal 0, Slideshow.new(index: 0, interval: 5).autoforward_seconds
  end

end
