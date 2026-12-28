# frozen_string_literal: true

module RebuildsWebsite
  extend ActiveSupport::Concern

  class_methods do
    def rebuilds_website_as(content_type)
      @website_rebuild_content_type = content_type.to_s
    end

    def website_rebuild_content_type
      @website_rebuild_content_type
    end
  end

  included do
    after_commit :enqueue_website_rebuild, on: %i[create update destroy]
  end

  private

  def enqueue_website_rebuild
    return if destroyed_by_association
    return unless website_rebuild_needed?

    content_type = self.class.website_rebuild_content_type
    return if content_type.blank?

    website&.schedule_rebuild!(content_type)
  end

  def website_rebuild_needed?
    return public_for_site? if destroyed?

    was_public_before_save? || public_for_site?
  end

  def public_for_site?
    published? && published_at.present? && published_at <= Time.current
  end

  def was_public_before_save?
    return false if previously_new_record?

    status_was = status_before_last_save
    published_at_was = published_at_before_last_save
    status_was == "published" && published_at_was.present? && published_at_was <= Time.current
  end
end
