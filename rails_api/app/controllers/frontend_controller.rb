class FrontendController < ApplicationController
  def index
    html = Rails.root.join('frontend.html').binread
    return unless stale?(etag: html, template: false, cache_control: { no_cache: true })

    send_data html, type: 'text/html', disposition: 'inline'
  end
end
