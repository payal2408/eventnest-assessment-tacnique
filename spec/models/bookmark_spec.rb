require 'rails_helper'

RSpec.describe Bookmark, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:event).counter_cache(true) }
  end

  describe 'validations' do
    subject { create(:bookmark) }

    it {
      should validate_uniqueness_of(:user_id).scoped_to(:event_id).with_message('has already bookmarked this event')
    }

    it 'requires user to be an attendee' do
      organizer = create(:user, :organizer)
      event = create(:event)
      bookmark = build(:bookmark, user: organizer, event: event)

      expect(bookmark).not_to be_valid
      expect(bookmark.errors[:user]).to include('must be an attendee to bookmark events')
    end

    it 'allows attendees to bookmark' do
      attendee = create(:user, role: 'attendee')
      event = create(:event)
      bookmark = build(:bookmark, user: attendee, event: event)

      expect(bookmark).to be_valid
    end
  end

  describe 'database constraints' do
    it 'enforces unique user-event combination at database level' do
      attendee = create(:user, role: 'attendee')
      event = create(:event)
      create(:bookmark, user: attendee, event: event)

      duplicate = build(:bookmark, user: attendee, event: event)
      expect { duplicate.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end

  describe 'counter cache' do
    it 'increments bookmarks_count on event when bookmark is created' do
      event = create(:event)
      attendee = create(:user, role: 'attendee')

      expect do
        create(:bookmark, user: attendee, event: event)
      end.to change { event.reload.bookmarks_count }.from(0).to(1)
    end

    it 'decrements bookmarks_count on event when bookmark is destroyed' do
      event = create(:event)
      attendee = create(:user, role: 'attendee')
      bookmark = create(:bookmark, user: attendee, event: event)

      expect do
        bookmark.destroy!
      end.to change { event.reload.bookmarks_count }.from(1).to(0)
    end
  end

  describe 'dependent destroy' do
    it 'is destroyed when user is destroyed' do
      attendee = create(:user, role: 'attendee')
      event = create(:event)
      create(:bookmark, user: attendee, event: event)

      expect { attendee.destroy }.to change(Bookmark, :count).by(-1)
    end

    it 'is destroyed when event is destroyed' do
      attendee = create(:user, role: 'attendee')
      event = create(:event)
      create(:bookmark, user: attendee, event: event)

      expect { event.destroy }.to change(Bookmark, :count).by(-1)
    end
  end
end
