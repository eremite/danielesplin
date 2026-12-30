class Slideshow < ApplicationRecord

  THROWBACK_DAY_SPAN = 7

  before_validation :set_photo_ids

  validates :photo_ids, presence: true

  attr_accessor :index

  def forward_url
    return "ss/#{id}/#{index + 1}" if photo_ids[index + 1].present?
    'ss' if throwback?
  end

  def photo
    Photo.find_by(id: photo_ids[index])
  end

  def autoforward_seconds
    return 0 if photo&.image.blank?
    if throwback?
      photo.image.previewable? ? 0 : (interval || 90)
    elsif photo.image.metadata[:duration]
      photo.image.metadata[:duration].to_i + 1
    else
      interval.presence || 3
    end
  end

  private

  def throwback?
    year.blank?
  end

  def set_photo_ids
    if year.present?
      range = Time.zone.local(year).all_year
      self.photo_ids = scoped_photos.at_asc.joins(:posts).where(posts: { at: range }).ids
    else
      self.photo_ids = throwback_photos.ids
    end
  end

  def throwback_photos
    day_of_year = Time.current.strftime('%j').to_i
    range = (day_of_year - THROWBACK_DAY_SPAN)..(day_of_year + THROWBACK_DAY_SPAN)
    if range.first < 1 || range.last > 366
      low_bound = ((range.first - 1) % 366) + 1
      high_bound = ((range.last - 1) % 366) + 1
      scoped_photos.where(julian_func.gteq(low_bound).or(julian_func.lteq(high_bound)))
    else
      scoped_photos.where(julian_func.between(range))
    end
  end

  def julian_func
    Arel::Nodes::NamedFunction.new(
      'CAST', [
        Arel::Nodes::NamedFunction.new('strftime', [Arel::Nodes.build_quoted('%j'), Photo.arel_table[:at]])
        .as('INTEGER')
      ]
    )
  end

  def scoped_photos
    Photo.where(hidden: false)
  end

end
