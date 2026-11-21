require 'test_helper'

class MealPlansControllerTest < ActionDispatch::IntegrationTest

  setup do
    login(:admin)
  end

  test 'create' do
    AI.stub :ask, 'Ramen' do
      post '/meal_plans'
    end
    assert_redirected_to :lessons
  end

end
