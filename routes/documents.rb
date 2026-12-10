# frozen_string_literal: true

class Example
  plugin UploadServing

  hash_branch('documents') do |r|
    rodauth.require_authentication

    # Direct uploads from upload.js land in :cache here, one file per request
    r.on('cache') { r.run DocumentUploader.upload_endpoint(:cache, **direct_upload_options) }

    r.is do
      r.get do
        @documents = Document.where(account_id: current_account.id).reverse(:id).limit(10).all
        view('documents/index')
      end

      r.post do
        # files[] is cached-file JSON from upload.js or raw multipart files from the <noscript> input
        files = Array(r.params['files'])
        # A cache id names its uploader, another session's cached file must not attach
        r.halt(422) unless files.all? { |file| UploadServing.cache_owned?(file, current_account.id) }
        @pending = files.map { |file| Document.new(account_id: current_account.id, file: file) }
        failed   = @pending.reject(&:valid?)
        if failed.empty?
          DB.transaction do
            @pending.each do |record|
              record.file_attacher.create_derivatives
              record.save_changes
            end
          end
          flash[:notice] = t('uploads.uploaded', count: @pending.size,
                                                 default: "Uploaded #{@pending.size} file(s)")
          r.redirect '/documents'
        else
          # Render, not redirect, so the form replays the cached uploads in hidden fields
          errors = failed.flat_map { |u| u.errors.full_messages }.uniq.join(', ')
          flash.now[:error] = t('uploads.failed', errors: errors, default: "Upload failed: #{errors}")
          @documents = Document.where(account_id: current_account.id).reverse(:id).limit(10).all
          view('documents/index')
        end
      end
    end

    owned = ->(id) { Document.where(account_id: current_account.id)[id] }
    r.get(Integer, 'thumb') { |id| serve_shrine_file(owned.call(id), r, derivative: :thumb) }
    r.get(Integer)          { |id| serve_shrine_file(owned.call(id), r) }
  end
end
