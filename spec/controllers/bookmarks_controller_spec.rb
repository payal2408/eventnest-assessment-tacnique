# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Api::V1::BookmarksController, type: :request do
  let(:organizer) { create(:user, :organizer) }
  let(:attendee) { create(:user, role: 'attendee') }
  let(:other_attendee) { create(:user, role: 'attendee') }
  let(:event) do
    create(:event, user: organizer, status: 'published', starts_at: 2.weeks.from_now,
                   ends_at: 2.weeks.from_now + 3.hours)
  end

  def auth_headers(user)
    token = user.generate_jwt
    { 'Authorization' => "Bearer #{token}" }
  end

  describe 'POST /api/v1/events/:event_id/bookmark' do
    context 'when user is an attendee' do
      it 'bookmarks the event' do
        post "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(attendee)

        expect(response).to have_http_status(:created)
        data = JSON.parse(response.body)
        expect(data['event_id']).to eq(event.id)
        expect(data['message']).to eq('Event bookmarked successfully')
      end

      it 'returns error for duplicate bookmark' do
        create(:bookmark, user: attendee, event: event)

        post "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(attendee)

        expect(response).to have_http_status(:unprocessable_entity)
        data = JSON.parse(response.body)
        expect(data['errors']).to include('User has already bookmarked this event')
      end

      it 'returns not found for non-existent event' do
        post '/api/v1/events/999999/bookmark', headers: auth_headers(attendee)

        expect(response).to have_http_status(:not_found)
      end
    end

    context 'when user is an organizer' do
      it 'returns forbidden' do
        post "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(organizer)

        expect(response).to have_http_status(:forbidden)
        data = JSON.parse(response.body)
        expect(data['error']).to eq('Only attendees can manage bookmarks')
      end
    end

    context 'when user is unauthenticated' do
      it 'returns unauthorized' do
        post "/api/v1/events/#{event.id}/bookmark"

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'DELETE /api/v1/events/:event_id/bookmark' do
    context 'when user is an attendee' do
      it 'removes the bookmark' do
        create(:bookmark, user: attendee, event: event)

        delete "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(attendee)

        expect(response).to have_http_status(:ok)
        data = JSON.parse(response.body)
        expect(data['message']).to eq('Bookmark removed successfully')
        expect(Bookmark.where(user: attendee, event: event)).not_to exist
      end

      it 'returns not found when bookmark does not exist' do
        delete "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(attendee)

        expect(response).to have_http_status(:not_found)
      end
    end

    context 'when user is an organizer' do
      it 'returns forbidden' do
        delete "/api/v1/events/#{event.id}/bookmark", headers: auth_headers(organizer)

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'GET /api/v1/bookmarks' do
    context 'when user is an attendee' do
      it "returns the user's bookmarks" do
        event2 = create(:event, user: organizer, status: 'published', starts_at: 3.weeks.from_now,
                                ends_at: 3.weeks.from_now + 3.hours)
        create(:bookmark, user: attendee, event: event)
        create(:bookmark, user: attendee, event: event2)
        create(:bookmark, user: other_attendee, event: event)

        get '/api/v1/bookmarks', headers: auth_headers(attendee)

        expect(response).to have_http_status(:ok)
        data = JSON.parse(response.body)
        expect(data.length).to eq(2)
        expect(data.map { |b| b['event']['id'] }).to contain_exactly(event.id, event2.id)
      end

      it 'returns empty array when no bookmarks' do
        get '/api/v1/bookmarks', headers: auth_headers(attendee)

        expect(response).to have_http_status(:ok)
        data = JSON.parse(response.body)
        expect(data).to eq([])
      end

      it 'does not return other users bookmarks' do
        create(:bookmark, user: other_attendee, event: event)

        get '/api/v1/bookmarks', headers: auth_headers(attendee)

        expect(response).to have_http_status(:ok)
        data = JSON.parse(response.body)
        expect(data.length).to eq(0)
      end
    end

    context 'when user is an organizer' do
      it 'returns forbidden' do
        get '/api/v1/bookmarks', headers: auth_headers(organizer)

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'GET /api/v1/events/:event_id/bookmark/count' do
    context 'when user is the event organizer' do
      it 'returns the bookmark count' do
        create(:bookmark, user: attendee, event: event)
        create(:bookmark, user: other_attendee, event: event)

        get "/api/v1/events/#{event.id}/bookmark/count", headers: auth_headers(organizer)

        expect(response).to have_http_status(:ok)
        data = JSON.parse(response.body)
        expect(data['bookmarks_count']).to eq(2)
        expect(data['event_id']).to eq(event.id)
      end

      it 'returns zero when no bookmarks' do
        get "/api/v1/events/#{event.id}/bookmark/count", headers: auth_headers(organizer)

        expect(response).to have_http_status(:ok)
        data = JSON.parse(response.body)
        expect(data['bookmarks_count']).to eq(0)
      end
    end

    context 'when user is a different organizer' do
      it 'returns forbidden' do
        other_organizer = create(:user, :organizer)

        get "/api/v1/events/#{event.id}/bookmark/count", headers: auth_headers(other_organizer)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'when user is an attendee' do
      it 'returns forbidden' do
        get "/api/v1/events/#{event.id}/bookmark/count", headers: auth_headers(attendee)

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
