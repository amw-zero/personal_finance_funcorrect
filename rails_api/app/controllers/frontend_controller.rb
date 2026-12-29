class FrontendController < ApplicationController
  def index
    response.headers['Cache-Control'] = 'no-cache'
    send_file Rails.root.join('public', 'index.html'), type: 'text/html', disposition: 'inline'
  end
end
