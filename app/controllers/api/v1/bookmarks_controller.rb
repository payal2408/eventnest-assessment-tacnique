module Api
  module V1
    class BookmarksController < ApplicationController
      before_action :require_attendee!, only: %i[create destroy index]
      before_action :require_organizer!, only: [:count]

      rescue_from ActiveRecord::RecordNotFound do |e|
        render json: { error: e.message }, status: :not_found
      end

      def index
        bookmarks = current_user.bookmarks.includes(:event).order(created_at: :desc)

        render json: bookmarks.map { |bookmark|
          {
            id: bookmark.id,
            event: {
              id: bookmark.event.id,
              title: bookmark.event.title,
              venue: bookmark.event.venue,
              starts_at: bookmark.event.starts_at,
              category: bookmark.event.category
            },
            created_at: bookmark.created_at
          }
        }
      end

      def create
        event = Event.find(params[:event_id])
        bookmark = current_user.bookmarks.new(event: event)

        if bookmark.save
          render json: {
            id: bookmark.id,
            event_id: bookmark.event_id,
            message: 'Event bookmarked successfully'
          }, status: :created
        else
          render json: { errors: bookmark.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        bookmark = current_user.bookmarks.find_by!(event_id: params[:event_id])
        bookmark.destroy!

        render json: { message: 'Bookmark removed successfully' }
      end

      def count
        event = Event.find(params[:event_id])

        unless event.user_id == current_user.id
          return render json: { error: 'Only the event organizer can view bookmark counts' }, status: :forbidden
        end

        render json: { event_id: event.id, bookmarks_count: event.bookmarks_count }
      end

      private

      def require_attendee!
        render json: { error: 'Only attendees can manage bookmarks' }, status: :forbidden unless current_user.attendee?
      end

      def require_organizer!
        return if current_user.organizer?

        render json: { error: 'Only organizers can access this resource' },
               status: :forbidden
      end
    end
  end
end
