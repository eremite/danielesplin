require 'test_helper'

class SlideshowsControllerTest < ActionDispatch::IntegrationTest

  test 'index' do
    get '/ss'
    assert_response :redirect
  end

  test 'show' do
    slideshows(:base).update_columns(photo_ids: [photos(:base).id])
    get "/ss/#{slideshows(:base).id}/0"
    assert_response :success
  end

end
