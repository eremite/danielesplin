class GenerateJokesJob < ApplicationJob

  queue_as :default

  retry_on RubyLLM::ServiceUnavailableError, attempts: 3, wait: 5.minutes

  def perform
    create_jokes_lesson if todays_jokes_lesson.nil?
  end

  private

  def todays_jokes_lesson
    user.lessons.find_by(created_at: Time.current.all_day, title: title)
  end

  def title
    'Jokes'
  end

  def user
    User.find_by(role: 'father')
  end

  def create_jokes_lesson
    user.lessons.create!(body: AI.ask(jokes_lesson_prompt), title: title)
  end

  def jokes_lesson_prompt
    <<~PROMPT
      Generate 2 unique dad jokes. Format in html, not markdown.
      Do NOT use any of these previously generated jokes: #{recent_jokes}
    PROMPT
  end

  def recent_jokes
    user.lessons.where(title: title).limit(25).pluck(:body).join("\n")
  end

end
