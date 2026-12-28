# frozen_string_literal: true

class WebsiteRebuildIntegrationsController < ApplicationController
  before_action :set_website

  def show
    @dispatch_url = @website.rebuild_webhook_url.presence || t("website_rebuild.dispatch_placeholder")
  end

  private

  def set_website
    @website = accessible_websites.find(params[:website_id])
  end
end
