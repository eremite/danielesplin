class SlideshowsController < ApplicationController

  def index
    slideshow = Slideshow.create(params.permit(:interval, :year))
    if slideshow.persisted?
      redirect_to "/ss/#{slideshow.id}/0"
    else
      redirect_to :root, alert: slideshow.errors.full_messages.to_sentence
    end
  end

  def show
    @slideshow = Slideshow.find(params.expect(:slideshow_id))
    @slideshow.index = params.expect(:index).to_i
  end

  private

  def authorized?
    return true unless Rails.env.production?
    ENV['PHOTO_FRAME_IP'].to_s.split.include?(request.remote_ip)
  end

end
