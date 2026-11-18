require 'test_helper'

class GenerateJokesJobTest < ActiveJob::TestCase

  test 'perform creates joke' do
    user = users(:base).tap { |u| u.update_columns(role: 'father') }
    user.lessons.destroy_all
    AI.stub :ask, 'Joke!' do
      GenerateJokesJob.perform_now
    end
    lesson = Lesson.last
    assert_not_nil lesson
    assert_equal 'Joke!', lesson.body
    assert_equal 'Jokes', lesson.title
  end

end
