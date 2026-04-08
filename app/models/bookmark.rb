class Bookmark < ApplicationRecord
  belongs_to :user
  belongs_to :event, counter_cache: true

  validates :user_id, uniqueness: { scope: :event_id, message: 'has already bookmarked this event' }
  validate :user_must_be_attendee

  private

  def user_must_be_attendee
    errors.add(:user, 'must be an attendee to bookmark events') unless user&.attendee?
  end
end
