module IssuesAndMessagesControllersSharedPatch
    def self.included(base)
      base.send(:include, InstanceMethods)
      base.send(:before_action, :init_users_cache, only: [:show])
    end
    
    module InstanceMethods
      def init_users_cache
        @users_cache = Hash.new
      end

      def expand_collapse_notes_or_messages(entities, getPreview, shouldExcludeEntity, getRegExToHideContent, getRegExesToHideOtherElements) 
        if (AdvancedMessengerSettings.get_setting(:disable_fix_for_scroll_to_anchor) == '1' || !User.current.logged?)
          return
        end
        # Only an HTML response is rewritten (not JSON/XML API, atom, pdf).
        # Since Redmine 6.0 IssuesController#show loads @journals for API requests only with ?include=journals,
        # so entities can be nil there.
        return if entities.nil? || response.media_type != 'text/html'

        entities.each do |entity|
          if shouldExcludeEntity.call(entity)
            next
          end  
          
          read_by_current_user = JSON.parse(entity.read_by_users)[User.current.id.to_s]
          expanded = false
          if read_by_current_user == nil || read_by_current_user["read"] == AdvancedMessengerHelper::READ || read_by_current_user["read"] == AdvancedMessengerHelper::READ_BRIEFLY || read_by_current_user["read"] == nil && !read_by_current_user["collapsed"]
            expanded = true
          end 
          #==========Add the content preview besides the actual content and hide/show the content/content preview==============
          # Inserted by string concatenation (not as a gsub replacement), so `\` needs no escaping
          # (see https://redmine.xops-online.com/issues/35061)
          truncated_notes = CGI::escapeHTML(getPreview.call(entity))
          if (read_by_current_user != nil && read_by_current_user["read"] != nil) 
            if (read_by_current_user["read"] == AdvancedMessengerHelper::UNREAD) 
              note_preview = "<span class='collapse-message-unread'>
                                #{t(:message_collapsed_unread)}
                              </span>"
            elsif (read_by_current_user["read"] == AdvancedMessengerHelper::IGNORED)
              note_preview ="<span class='collapse-message-ignored'>
                                #{t(:message_collapsed_ignored)}
                              </span>"
            else
              note_preview ="<span class='collapse-message-read'>
                                #{t(:message_collapsed_read)}
                              </span>
                              <span class='collapse-message-preview'>
                                #{truncated_notes}
                              </span>"
            end
          else 
            note_preview = "<span class='collapse-message'>
                              #{t(:message_collapsed)}
                            </span>
                            <span class='collapse-message-preview'> 
                              #{truncated_notes}
                            </span>"
          end

          # The regex matches up to (and including) the opening tag of the content div (e.g. <div id="journal-42-notes" class="wiki">).
          # Its closing tag is searched by counting the nested divs: the content may contain divs, e.g.
          # Redmine >= 6 wraps each code block in <div class="pre-wrapper"> (see Redmine::WikiFormatting::CopypreScrubber)
          body = response.body
          match = body.match(/#{getRegExToHideContent.call(entity.id.to_s)}/)
          content_start = match&.end(0)
          content_end = content_start && find_matching_closing_div(body, content_start)
          if content_end
            response.body = body[0...content_start] +
                  "<div class='message-content #{!expanded ? " ram-hidden" : ""}'>" +
                    body[content_start...content_end] +
                  "</div>
                  <p class='message-preview #{expanded ? " ram-hidden" : ""}'> 
                    #{!expanded ? note_preview : ""} 
                  </p>" +
                  body[content_end..]
          end
          
          #==========In case not expanded hide other elements(e.g : .details, .thumbnails, .attachments divs)==============
          if !expanded
            getRegExesToHideOtherElements.call(entity.id.to_s).each do |regExToHideElement|
              response.body = response.body.gsub(/#{regExToHideElement}/, '\\1 ram-hidden\\2')
            end  
          end  
        end
      end

      private

      # Returns the index of the </div> closing the div whose content starts at `from`, skipping the nested divs; nil if not found.
      # The content is sanitized wiki HTML, so a literal "<div" in text is escaped as "&lt;div" and doesn't disturb the count.
      def find_matching_closing_div(html, from)
        depth = 0
        pos = from
        while (tag = html.match(/<(\/)?div\b[^>]*>/i, pos))
          if tag[1]
            return tag.begin(0) if depth == 0
            depth -= 1
          else
            depth += 1
          end
          pos = tag.end(0)
        end
        nil
      end
    end    
end
