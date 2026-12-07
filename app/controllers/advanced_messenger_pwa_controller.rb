# Serves the PWA files (manifest, service worker, icons, offline page) from assets/pwa
# under a stable URL: /advanced_messenger/pwa/<file>.
#
# Before Redmine 6 these files were mirrored to public/plugin_assets/redmine_advanced_messenger/pwa/
# and had a stable URL. Since Redmine 6 (Propshaft) plugin assets are only served with a digest
# in the file name (e.g. service-worker-41deebad.js), which does not work for a PWA: the service
# worker URL must be stable and the manifest / service worker reference their siblings by plain name.
#
# These are static, public files (as they were before), so no login / Redmine session is needed.
class AdvancedMessengerPwaController < ActionController::Base
  PWA_DIR = File.expand_path('../../assets/pwa', __dir__)

  # static public files: no CSRF / cross-origin JS check (otherwise GET service-worker.js => 422)
  skip_forgery_protection

  def show
    # only plain file names that exist in assets/pwa (prevents path traversal)
    file_name = File.basename(params[:file].to_s)
    path = File.join(PWA_DIR, file_name)
    unless file_name == params[:file].to_s && File.file?(path)
      head :not_found
      return
    end

    # the service worker must always be revalidated, so that updates are picked up
    if file_name == 'service-worker.js'
      response.headers['Cache-Control'] = 'no-cache'
    else
      expires_in 1.day, public: true
    end
    send_file path, type: Rack::Mime.mime_type(File.extname(file_name), 'application/octet-stream'), disposition: 'inline'
  end
end
