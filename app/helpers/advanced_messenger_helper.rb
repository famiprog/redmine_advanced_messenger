module AdvancedMessengerHelper
    # needed for truncate_message for using escape_javascript and truncate methods
    include ActionView::Helpers::JavaScriptHelper
    include ActionView::Helpers::TextHelper

    UNREAD = 0
    READ = 1
    READ_BUT_COLLAPSED = 2
    IGNORED = 3
    READ_BRIEFLY = 4

    # Returns [first_unread_journal_id, unread_count_for_current_user, unread_for_others_hash, first_unread_note_indice].
    # Journal id is for POST .../update_journal_read_by_users; note_indice is for #note- anchors and mark_not_visible redirect (Redmine anchors use indice, not journal PK).
    def getUnreadJournalsStatus(journals)
        result = getUnreadEntitiesStatus(journals, "id", lambda {|entity| return entity.notes? })
        journal_id = result[0]
        note_indice = -1
        if journal_id != -1
            entry = journals.find { |j| j.id.to_s == journal_id.to_s }
            note_indice = entry&.indice || journal_id
        end
        result + [note_indice]
    end

    def getUnreadMessagesStatus(messages)
        return getUnreadEntitiesStatus(messages, "id")
    end 

    def getFirstReadBrieflyNotification(readableEntities, indexField)
        readableEntities.each_with_index do |entity, index|
            next unless entity.read_by_users
            JSON.parse(entity.read_by_users).each do |userId, value|
                return entity.send(indexField) if value["read"] == READ_BRIEFLY && userId == User.current.id.to_s
            end
        end
        # w/o this, the result of each_with_index (i.e. the array) would be returned
        nil
    end

    # The first message (topic or reply) w/ read_status, for the current user. nil if none.
    def getFirstMessage(topic, read_status)
        Message.where("read_by_users ILIKE ?", "%\"#{User.current.id}\":{\"read\":#{read_status}%").where("parent_id = :topic_id OR (parent_id IS NULL AND id = :topic_id)", topic_id: topic.id).order(:created_on).first
    end

    def getFirstMessageIdAndPageNumber(topic, read_status)
        message = getFirstMessage(topic, read_status)
        return [-1, -1] if message.nil?
        if message.parent_id.nil?
            page_number = -1
            message_id = -1
        else
            page_number = ((Message.where(parent_id: topic.id).order(:created_on).index(message) + 1).to_f / MessagesController::REPLIES_PER_PAGE).ceil
            message_id = message.id
        end
        return [message_id, page_number]
    end

    def getUnreadEntitiesStatus(readableEntities, indexField, filterCondition = lambda {|entity| return true })
        unread_notifications_for_current_user = 0;
        unread_notifications_for_others = Hash.new;
        first_unread_notification_index = -1;

        readableEntities.each_with_index do |entity, index|
            next if entity.read_by_users == nil || !filterCondition.call(entity)
            read_by_users = JSON.parse(entity.read_by_users)
            read_by_users.each do |userId, value|
                if read_by_users[userId]["read"] == UNREAD
                    if userId == User.current.id.to_s 
                        unread_notifications_for_current_user += 1
                        if first_unread_notification_index == -1 
                            first_unread_notification_index = entity.send(indexField)
                        end
                    else
                        if unread_notifications_for_others[userId] == nil
                            user = User.find(userId) rescue nil
                            if user == nil
                                read_by_users.delete(userId)
                                next
                            end
                            unread_notifications_for_others[userId] = NotificationsStatus.new(0, (user.firstname.capitalize + " " +  user.lastname.capitalize))  
                        end
                        unread_notifications_for_others[userId].count += 1
                    end
                end
            end
        end
        return [first_unread_notification_index, unread_notifications_for_current_user, unread_notifications_for_others]
    end

    # { issue_id => NotificationsStatus }, ordered by the last note (most recent first)
    # scope_issue: only this issue and its subtasks (recursively). @see BottomRightPanelTad.feature_SN_show_notifications
    def getNotificationsGroupByIssues(read_status, scope_issue = nil)
        notifications = Journal.where("notes != '' AND notes IS NOT NULL AND read_by_users ILIKE ?", "%\"#{User.current.id}\":{\"read\":#{read_status}%")
            .includes(:user, :issue => [:project, :tracker, :status]).order("created_on desc")
        notifications = notifications.where(journalized_type: 'Issue', journalized_id: scope_issue.self_and_descendants.select(:id)) if scope_issue
        return getNotificationsGroupByParentEntity(notifications, lambda { |entity| entity.issue })
    end

    # { topic_id => NotificationsStatus }, ordered by the last message (most recent first)
    def getNotificationsGroupByTopic(read_status)
        notifications = Message.where("read_by_users ILIKE ?", "%\"#{User.current.id}\":{\"read\":#{read_status}%")
            .includes(:author, :board => :project, :parent => { :board => :project }).order("created_on desc")
        return getNotificationsGroupByParentEntity(notifications, lambda { |entity| entity.root })
    end

    def getNotificationsGroupByParentEntity(notifications, getParent) 
        grouped_notifications = Hash.new

        notifications.each do |entity|
            parentEntity = getParent.call(entity)
            if grouped_notifications[parentEntity.id] != nil
                notification_status = grouped_notifications[parentEntity.id]
            else
                # we set user to nil because is always the current user
                notification_status = NotificationsStatus.new(0, nil, parentEntity)
                # notifications are ordered desc, so the first one per parent is the most recent
                notification_status.last_notification = entity
                grouped_notifications[parentEntity.id] = notification_status
            end
            notification_status.count += 1 
            notification_status.add_author_of(entity)
        end
        return grouped_notifications
    end

    # In memory, from the result of getNotificationsGroupBy*(). Projects sorted alphabetically; within a project, the order is kept.
    # => { project_id => { project:, notifications: { parent_id => NotificationsStatus } } }
    def groupNotificationsByProject(grouped_notifications)
        grouped = Hash.new { |h, k| h[k] = { project: nil, notifications: {} } }
        grouped_notifications.each do |parent_id, notification_status|
            parent = notification_status.parent
            project = parent.is_a?(Issue) ? parent.project : parent.board&.project
            project_id = project ? project.id : 'no_project'
            grouped[project_id][:project] ||= project
            grouped[project_id][:notifications][parent_id] = notification_status
        end
        grouped.sort_by { |_, data| data[:project] ? data[:project].name.downcase : 'zzzz' }.to_h
    end

    def getNotificationsForCurrentUserCountByStatus(status)
        unread_issues_notifications_count = Journal.where("notes != '' AND notes IS NOT NULL AND read_by_users ILIKE ?", '%"' + User.current.id.to_s + "\":{\"read\":#{status}%").count
        unread_forum_messages_count = Message.where("read_by_users ILIKE ?", '%"' + User.current.id.to_s + "\":{\"read\":#{status}%").count
        return unread_forum_messages_count + unread_issues_notifications_count;
    end

    def getUsersReadStatus(read_by_users)
        read_by_users = JSON.parse(read_by_users)
        read_statuses = Hash.new
        # Not always a global cache is needed. 
        # Only in case getUsersReadStatus() is caller repeatedly: e.g. Called for every journal/message when displaying the issues/forum topic page with all its notes/forum messages
        # For the case getUsersReadStatus() is called only once, the global cache is not needed : e.g. After updating the read status of a single note/message (@see update_journal_read_by_users.js.erb) 
        users_cache = @users_cache != nil ? @users_cache : Hash.new
        users = Hash.new
        read_by_users.keys.each_with_index do |user_id, index|
            if (!read_by_users[user_id]["read"]) 
                # no read status for this user i.e. the note is not of interest for him
                next
            end
            if (users_cache[user_id] == nil)
            	user = User.find(user_id) rescue nil
                if user == nil
                    read_by_users.delete(user_id)
                    next
                end
            	user_short = Hash.new
            	user_short["firstname"] = user.firstname
            	user_short["lastname"] = user.lastname
            	user_short["link"] = link_to_user(user)
            	users_cache[user_id] = user_short 
			end
            users[user_id] = users_cache[user_id]
            read_by_user = read_by_users[user_id] 
            # For the moment the changing of the read status doesn't have an associated activity so no need to link to the activity page
            #read_by_user["date"] =  l(:label_time_ago, :time => time_tag(read_by_user["date"].to_time).html_safe);
            read_by_user["date"] =  l(:label_time_ago, :time => time_tag_without_link_to_activity(read_by_user["date"].to_time).html_safe);
            read_statuses[user_id] = read_by_user
        end
        return { users: users, read_statuses: read_statuses }
    end
    
    def time_tag_without_link_to_activity(time) 
        return content_tag('abbr', l(:label_time_ago, :time => distance_of_time_in_words(Time.now, time)), :title => format_time(time))
    end

    def is_journal_visible (journal)
        return journal.journalized.visible? && User.current.allowed_to?(:view_issues, journal.journalized.project) && (!journal.private_notes? || User.current.allowed_to?(:view_private_notes, journal.journalized.project) || journal.user.id == User.current.id)
    end

    def is_message_visible (message)
        return message.visible?();  
    end

    def truncate_message_and_escape_javascript(message, options = {length: 150, omission: "...", escape: false, addTruncatePrefix: false})
        return escape_javascript(truncate_message(message, options))
    end    

    # Truncate the message if it's not blank.
    # Type options = { length, omission, separator, escape }, default: {length: 150, omission: "...", escape: false}
    # If options contains addTruncatePrefix = true then l(:message_truncated) will be added as prefix for the truncated message
    # Default length is 150, so the real length for the message will be 147 because the default for omission contains 3 characters as well and disable escape for HTML.
    # Check https://api.rubyonrails.org/classes/ActionView/Helpers/TextHelper.html#method-i-truncate for more documentation.
    def truncate_message(message, options = {length: 150, omission: "...", escape: false, addTruncatePrefix: false})
        return "" if message.blank?
        return truncate(message, options) if !options[:addTruncatePrefix]

        initialMessageLength = message.length
        messageAfterTruncate = truncate(message, options)
        return (initialMessageLength != messageAfterTruncate.length ? "[#{l(:message_truncated)}] " : "") + messageAfterTruncate
    end

    def check_if_teaser_and_user_not_excepted_from_teaser(user_id)
        return Setting.plugin_redmine_advanced_messenger[:notifications_mail_option] == 'teaser' && !Array(Setting.plugin_redmine_advanced_messenger[:user_excepted_from_the_teaser_process_option].map(&:to_i)).include?(user_id)
    end

    def get_notifications_count_for_user(user, status)
        # Temporarily switch to the target user for notification calculations
        original_user = User.current
        User.current = user
        
        count = getNotificationsForCurrentUserCountByStatus(status)
        
        return count
    ensure
        # Restore the original user
        User.current = original_user if defined?(original_user)
    end

    def notification_count_color(read_status)
        read_status == UNREAD ? AdvancedMessengerCommon::COLOR_UNREAD : AdvancedMessengerCommon::COLOR_READ_BRIEFLY
    end

    def render_issue_notification_line(notification_status, user, read_status, unread_link, show_project:, dev_mode: false)
        issue = notification_status.parent
        last_notification = notification_status.last_notification
        last_date = last_notification ? time_tag_without_link_to_activity(last_notification.created_on).html_safe : ""
        last_user = last_notification ? last_notification.user : nil
        user_info = last_user ? "by #{link_to_user(last_user, :class => 'notification-user-link')}" : ""
        display_info = user_info.blank? ? last_date : "#{user_info}, #{last_date}"

        li  = "<li #{notification_authors_attr(notification_status)}>"
        li += "<a href='#{unread_link}' style='color: #{notification_count_color(read_status)};'>(#{notification_status.count})</a>"
        li += " #{dev_go_mark_read_link(unread_link)}" if dev_mode
        li += " <a href='/advanced_messenger/#{issue.id}/-1/mark_not_visible_journals_as_ignored_and_redirect'>##{issue.id} #{issue.subject}</a>"
        li += " - <a href='/projects/#{issue.project.identifier}' style='color: #628DB6; font-weight: normal;'>#{issue.project.name}</a>" if show_project
        li += " <span style='color: #999; font-size: 0.9em;'>#{display_info}</span>"
        li += "</li>"
        li
    end

    def render_forum_notification_line(notification_status, user, read_status, unread_link, show_project:, dev_mode: false)
        topic = notification_status.parent
        last_notification = notification_status.last_notification
        last_date = last_notification ? time_tag_without_link_to_activity(last_notification.created_on).html_safe : ""
        last_user = last_notification ? last_notification.author : nil
        user_info = last_user ? "by #{link_to_user(last_user, :class => 'notification-user-link')}" : ""
        display_info = user_info.blank? ? last_date : "#{user_info}, #{last_date}"

        li  = "<li #{notification_authors_attr(notification_status)}>"
        li += "<a href='#{unread_link}' style='color: #{notification_count_color(read_status)};'>(#{notification_status.count})</a>"
        li += " #{dev_go_mark_read_link(unread_link)}" if dev_mode
        li += " <a href='/advanced_messenger/#{topic.board.id}/#{topic.id}/-1/-1/mark_not_visible_messages_as_ignored_and_redirect'>##{topic.id} #{topic.subject}</a>"
        li += " - <a href='/projects/#{topic.board.project.identifier}' style='color: #628DB6; font-weight: normal;'>#{topic.board.project.name}</a>" if show_project
        li += " <span style='color: #999; font-size: 0.9em;'>#{display_info}</span>"
        li += "</li>"
        li
    end

    def render_notification_line(notification_status, user, read_status, unread_link, show_project:, dev_mode: false)
        if notification_status.parent.is_a?(Issue)
            render_issue_notification_line(notification_status, user, read_status, unread_link, show_project: show_project, dev_mode: dev_mode)
        else
            render_forum_notification_line(notification_status, user, read_status, unread_link, show_project: show_project, dev_mode: dev_mode)
        end
    end

    # Icon before the name of the issue/topic: like the red/orange link, but the target note/message is also marked as "Read".
    # Always rendered (in dev mode); shown only if the action is enabled in the header (CSS, w/o reload). @see MP_MyPageTad.feature_DM_dev_mode
    def dev_go_mark_read_link(unread_link)
        "<a href='#{unread_link}&mark_read=1' class='ram-dev-go-mark-read ram-dev-go-mark-read-icon' title='#{ERB::Util.h(t(:my_page_dev_go_to_first_mark_read))}'></a>"
    end

    # Logins of the authors of all the counted notes/messages (not only of the last one). @see MP_MyPageTad.feature_FU_filter_users
    def notification_authors_attr(notification_status)
        "data-authors='#{ERB::Util.h(notification_status.author_logins.join(','))}'"
    end

    # Opens a `div.my-page-project-group`; the caller closes it.
    def render_project_group_header(project_data)
        project_total = project_data[:notifications].values.sum(&:count)
        s  = "<div class='my-page-project-group'>"
        s += "<h4 class='my-page-project-header'>"
        s += "<a href='/projects/#{project_data[:project].identifier}'>(#{project_total}) #{ERB::Util.h(project_data[:project].name)}</a>"
        s += "</h4>"
        s
    end

    # [key, label, css class of the cell, numeric sort?]; @see MP_MyPageTad.feature_DAT_display_as_table
    # Keys are used in local storage (sort criteria), so don't rename them lightly.
    def ram_table_columns
        [
            ['unread',       t(:unread_notifications), 'ram-unread',       true],
            ['id',           '#',                      'id',               true],
            ['project',      l(:field_project),        'project',          false],
            ['subject',      l(:field_subject),        'subject',          false],
            ['tracker',      l(:field_tracker),        'tracker',          false],
            ['status',       l(:field_status),         'status',           false],
            ['last_note_by', t(:my_page_table_last_note_by), 'ram-last-note-by', false],
            ['last_note_at', t(:my_page_table_last_note_at), 'ram-last-note-at', true],
        ]
    end

    # JSON consumed by `ramInitMyPageDisplay()`, @see redmine_advanced_messenger.js
    def ram_table_config_json
        {
            columns: ram_table_columns.map { |key, label, _css, numeric| { key: key, label: label, numeric: numeric } },
            labels: {
                sort_by: t(:my_page_table_sort_by),
                add: t(:my_page_table_sort_add),
                remove: t(:my_page_table_sort_remove),
            }
        }.to_json
    end

    # Returns { sort: { key => value }, cells: { key => html } } for a row of the notifications table.
    def notification_table_row_data(notification_status, read_status, unread_link, dev_mode: false)
        parent = notification_status.parent
        last_notification = notification_status.last_notification
        if parent.is_a?(Issue)
            project = parent.project
            tracker = parent.tracker&.name.to_s
            status = parent.status&.name.to_s
            last_user = last_notification&.user
            title_link = "/advanced_messenger/#{parent.id}/-1/mark_not_visible_journals_as_ignored_and_redirect"
        else
            project = parent.board.project
            tracker = ""
            status = ""
            last_user = last_notification&.author
            title_link = "/advanced_messenger/#{parent.board.id}/#{parent.id}/-1/-1/mark_not_visible_messages_as_ignored_and_redirect"
        end
        last_date = last_notification&.created_on

        {
            sort: {
                'unread' => notification_status.count,
                'id' => parent.id,
                'project' => project.name,
                'subject' => parent.subject.to_s,
                'tracker' => tracker,
                'status' => status,
                'last_note_by' => last_user ? last_user.name : "",
                'last_note_at' => last_date ? last_date.to_i : 0,
            },
            cells: {
                'unread' => "<a href='#{unread_link}' style='color: #{notification_count_color(read_status)}; font-weight: bold;'>(#{notification_status.count})</a>",
                'id' => "<a href='#{title_link}'>#{parent.id}</a>",
                'project' => "<a href='/projects/#{project.identifier}' style='color: #628DB6; font-weight: normal;'>#{ERB::Util.h(project.name)}</a>",
                'subject' => "#{dev_mode ? dev_go_mark_read_link(unread_link) + ' ' : ''}<a href='#{title_link}' style='font-weight: bold;'>#{ERB::Util.h(parent.subject)}</a>",
                'tracker' => ERB::Util.h(tracker),
                'status' => ERB::Util.h(status),
                'last_note_by' => last_user ? link_to_user(last_user, :class => 'notification-user-link') : "",
                'last_note_at' => last_date ? "<span style='color: #999; font-size: 0.9em;'>#{time_tag_without_link_to_activity(last_date)}</span>" : "",
            }
        }
    end

    # Standard Redmine table visuals. Rows carry `data-sort-<key>` attributes; sorting is done client side.
    # @see MP_MyPageTad.feature_DAT_display_as_table
    def render_notifications_table(notification_statuses, read_status, links, dev_mode: false)
        columns = ram_table_columns
        s  = "<div class='autoscroll'><table class='list issues odd-even ram-notifications-table'>"
        s += "<thead><tr>"
        columns.each do |key, label, css, _numeric|
            s += "<th class='ram-sortable' data-col='#{key}'>#{ERB::Util.h(label)}</th>"
        end
        s += "</tr></thead><tbody>"
        notification_statuses.each_with_index do |notification_status, index|
            data = notification_table_row_data(notification_status, read_status, links[notification_status.parent], dev_mode: dev_mode)
            attrs = data[:sort].map { |key, value| "data-sort-#{key.tr('_', '-')}='#{ERB::Util.h(value.to_s)}'" }.join(' ')
            s += "<tr class='#{index.even? ? 'odd' : 'even'}' #{attrs} #{notification_authors_attr(notification_status)}>"
            columns.each do |key, _label, css, _numeric|
                s += "<td class='#{css}'>#{data[:cells][key]}</td>"
            end
            s += "</tr>"
        end
        s += "</tbody></table></div>"
        s
    end

    # Red/orange link: the target note/message is computed on click. @see MP_MyPageTad.feature_LUL_lazy_unread_link
    def issue_go_to_link(issue, go_to)
        "/advanced_messenger/#{issue.id}/-1/mark_not_visible_journals_as_ignored_and_redirect?go_to=#{go_to}"
    end

    def topic_go_to_link(topic, go_to)
        "/advanced_messenger/#{topic.board_id}/#{topic.id}/-1/-1/mark_not_visible_messages_as_ignored_and_redirect?go_to=#{go_to}"
    end

    # Renders only the variant needed (lines or table; flat or grouped by project). @see MP_MyPageTad.feature_AJX_render_only_needed_variant
    # Table (@see MP_MyPageTad.feature_DAT_display_as_table) or legacy lines (@see MP_MyPageTad.feature_lineDisplay)
    def render_notifications_list(notification_statuses, user, read_status, links, as_table:, show_project:, dev_mode: false)
        return render_notifications_table(notification_statuses, read_status, links, dev_mode: dev_mode) if as_table
        ul_attrs = show_project ? "style='list-style-type: none; padding-inline-start: 15px; font-weight: bold;'" : "class='my-page-project-notifications'"
        s = "<ul #{ul_attrs}>"
        notification_statuses.each do |notification_status|
            s += render_notification_line(notification_status, user, read_status, links[notification_status.parent], show_project: show_project, dev_mode: dev_mode)
        end
        s + "</ul>"
    end

    # Pagination: @see MP_MyPageTad.feature_PAG_pagination
    # scope_issue: only this issue and its subtasks; no forum sections. @see BottomRightPanelTad.feature_SN_show_notifications
    # dev_mode: renders the icons of the dev mode actions. @see MP_MyPageTad.feature_DM_dev_mode
    def generate_notifications_content(user = User.current, for_javascript = false, as_table: true, group_by_projects: false, show_all: false, scope_issue: nil, dev_mode: false)
        # Temporarily switch to the target user for notification calculations
        original_user = User.current
        User.current = user
        
        issues_or_forum_data = [{
            grouped_notifications: getNotificationsGroupByIssues(AdvancedMessengerHelper::UNREAD, scope_issue),
            get_link: lambda {|issue| issue_go_to_link(issue, "unread") },
            my_page_no_notifications_text: :my_page_all_issues_notifications_read,
            my_page_notifications_text: :my_page_issues_unread_notifications,
            mark_all_ignored_link: "ignore_all_unread_issues_notes",
            read_status: AdvancedMessengerHelper::UNREAD
        },
        {
            grouped_notifications: getNotificationsGroupByIssues(AdvancedMessengerHelper::READ_BRIEFLY, scope_issue),
            get_link: lambda {|issue| issue_go_to_link(issue, "read_briefly") },
            my_page_no_notifications_text: :my_page_no_issue_notifications_read_briefly,
            my_page_notifications_text: :my_page_read_briefly_issue_notifications,
            read_status: AdvancedMessengerHelper::READ_BRIEFLY
        }]
        issues_or_forum_data += [{
            grouped_notifications: getNotificationsGroupByTopic(AdvancedMessengerHelper::UNREAD),
            get_link: lambda {|topic| topic_go_to_link(topic, "unread") },
            my_page_no_notifications_text: :my_page_all_forum_notifications_read,
            my_page_notifications_text: :my_page_forum_unread_notifications,
            mark_all_ignored_link: "ignore_all_unread_forum_messages",
            read_status: AdvancedMessengerHelper::UNREAD
        },
        {
            grouped_notifications: getNotificationsGroupByTopic(AdvancedMessengerHelper::READ_BRIEFLY),
            get_link: lambda {|topic| topic_go_to_link(topic, "read_briefly") },
            my_page_no_notifications_text: :my_page_no_forum_notifications_read_briefly,
            my_page_notifications_text: :my_page_read_briefly_forum_notifications,
            read_status: AdvancedMessengerHelper::READ_BRIEFLY
        }] unless scope_issue
        
        content = ""
        
        issues_or_forum_data.each do |issues_or_forum|
            if issues_or_forum[:grouped_notifications].count == 0
                content += "<div style='margin-bottom:20px'>"
                content += "<h3 class='my-page-notification-heading'>(0) #{t(issues_or_forum[:my_page_no_notifications_text])}</h3>"
                content += "</div>"
                next
            end

            total_count = issues_or_forum[:grouped_notifications].values.sum(&:count)
            read_status = issues_or_forum[:read_status]
            # the most recent first => the first `limit` ones
            limit = show_all ? nil : AdvancedMessengerSettings.max_issues_initial_display
            all_notifications = issues_or_forum[:grouped_notifications]
            shown_notifications = limit && all_notifications.size > limit ? all_notifications.first(limit).to_h : all_notifications
            # computed once per parent (also for the "group by projects" display)
            links = Hash.new { |h, parent| h[parent] = issues_or_forum[:get_link].call(parent) }

            content += "<div class='my-page-notifications'>" unless for_javascript
            content += "<h3 class='my-page-notification-heading'>(#{total_count}) #{t(issues_or_forum[:my_page_notifications_text])}</h3>"

            content += "<div class='my-page-notifications #{group_by_projects ? 'grouped-display' : 'non-grouped-display'}'>"
            if group_by_projects
                groupNotificationsByProject(shown_notifications).each do |project_id, project_data|
                    next unless project_data[:project]
                    content += render_project_group_header(project_data)
                    content += render_notifications_list(project_data[:notifications].values, user, read_status, links, as_table: as_table, show_project: false, dev_mode: dev_mode)
                    content += "</div>"
                end
            else
                content += render_notifications_list(shown_notifications.values, user, read_status, links, as_table: as_table, show_project: true, dev_mode: dev_mode)
            end
            content += "</div>"
            if shown_notifications.size < all_notifications.size
                content += "<p class='ram-show-all'>#{ERB::Util.h(t(:my_page_showing_x_of_y, shown: shown_notifications.size, total: all_notifications.size))} "
                content += "<button type='button' class='ram-show-all-button'>#{ERB::Util.h(t(:my_page_show_all))}</button></p>"
            end

            content += "</div>" unless for_javascript
        end
        
        content.html_safe
    ensure
        # Restore the original user
        User.current = original_user if defined?(original_user)
    end
end
