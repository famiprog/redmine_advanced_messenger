class AdvancedMessengerController < ApplicationController
  include AdvancedMessengerHelper

  def update_journal_read_by_users
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end
    @journal = Journal.find_by(id: params[:id])
    update_entity_read_by_users(@journal, "journal", params[:id], params[:read_by_users],
                               method(:is_journal_visible),
                               lambda {|journal| @unread_notification_statuses = helpers.getUnreadJournalsStatus(journal.issue.visible_journals_with_index)})
  end

  def update_message_read_by_users
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end
    @message = Message.find_by(id: params[:id])
    update_entity_read_by_users(@message, "message", params[:id], params[:read_by_users],
                                method(:is_message_visible),
                                lambda {|message| 
                                        @replies =  @message.root.children
                                                                      .includes(:author, :attachments, {:board => :project})
                                                                      .reorder("#{Message.table_name}.created_on ASC, #{Message.table_name}.id ASC").
                                                                      to_a
                                        @unread_notification_statuses = helpers.getUnreadMessagesStatus([*@replies, @message.root])}
                                )
  end

  def update_entity_read_by_users(entity, entity_name, id, read_value, is_visible, response_setup)
    if entity == nil
      Rails.logger.error("Could not find  #{entity_name} #{id}")
      render_404
      return
    end
    
    if !is_visible.call(entity)
      Rails.logger.error("Current user doesn't have permissions to view #{entity_name} #{id}")
      render_403
      return
    end
    read_by_users = JSON.parse(entity.read_by_users);
    if not [AdvancedMessengerHelper::UNREAD.to_s, AdvancedMessengerHelper::READ_BRIEFLY.to_s, AdvancedMessengerHelper::READ.to_s, AdvancedMessengerHelper::READ_BUT_COLLAPSED.to_s, AdvancedMessengerHelper::IGNORED.to_s].include? read_value
      Rails.logger.error("#{read_value} is not a valid read status for a user")
      render_404
      return
    end

    set_current_user_new_read_collapsed_value(read_by_users, read_value);
    entity.read_by_users = read_by_users.to_json
    entity.save

    #setup variables needed in response (in update_journal_read_by_users.js.erb/update_message_read_by_users.js.erb)
    response_setup.call(entity)

    respond_to do |format|
      format.js
    end
  end

  # private helper method
  def set_current_user_new_read_collapsed_value(read_by_users, new_value)
    if read_by_users[User.current.id.to_s] == nil &&  new_value == AdvancedMessengerHelper::READ_BUT_COLLAPSED.to_s
      read_by_users[User.current.id.to_s] = {collapsed: 1}
    elsif read_by_users[User.current.id.to_s] != nil && read_by_users[User.current.id.to_s]["collapsed"] != nil && new_value == AdvancedMessengerHelper::READ.to_s
      read_by_users.delete(User.current.id.to_s)
    else  
      read_by_users[User.current.id.to_s] = {read: new_value.to_i, date: DateTime.now}
    end
  end

  def unread_notifications_count()
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end
    
    # read the details and compose notifications only if we are called from PWA (needs them to compose the notifications)
    # for the rest, use getNotificationsForCurrentUserCountByStatus()
    all_notifications = []
    if params[:for_pwa] == "true"
      # This can be generalized in two methods which call next SQL-s, in order to make the code easy to maintains
      unread_issues_notifications = Journal.where("notes != '' AND notes IS NOT NULL AND read_by_users ILIKE ?", '%"' + User.current.id.to_s + "\":{\"read\":#{AdvancedMessengerHelper::UNREAD}%")
      unread_forum_messages = Message.where("read_by_users ILIKE ?", '%"' + User.current.id.to_s + "\":{\"read\":#{AdvancedMessengerHelper::UNREAD}%")
    
      viewable_unread_issues_notifications = unread_issues_notifications.select do |notification|
          is_journal_visible(notification)
      end
      
      issue_notifications = viewable_unread_issues_notifications.map do |journal|
        {
          notificationId: journal.id,
          taskId: journal.journalized_id,
          taskSubject: journal.issue.subject,
          taskType: t(:label_issue),
          message: journal.notes,
          url: "/issues/#{journal.journalized_id}#note-#{journal.journalized.journals.order(:created_on).index(journal) + 1}",
          created_on: journal.created_on
        }
      end
    
      forum_notifications = unread_forum_messages.map do |message|
        taskId = message.parent_id.nil? ? message.id : message.parent_id
        {
          notificationId: message.id,
          taskId: taskId,
          parentTaskId: message.board_id,
          taskSubject: message.subject,
          taskType: t(:label_board),
          message: message.content,
          url: "/boards/#{message.board_id}/topics/#{taskId}" + (message.parent_id.nil? ? "" : "?page=#{((Message.where(parent_id: message.parent_id).order(:created_on).index(message) + 1).to_f / MessagesController::REPLIES_PER_PAGE).ceil}") + "#message-#{message.id}",
          created_on: message.created_on
        }
      end
    
      all_notifications = (issue_notifications + forum_notifications).sort_by { |n| n[:created_on] }.each do |n|
        # squish - remove spaces from start/end and then changes the remaining consecutive whitespace groups into one space each
        # " foo   bar    \n   \t   boo".squish # => "foo bar boo"
        n[:message] = truncate_message(n[:message].squish, {length: 150, omission: "...", escape: false, addTruncatePrefix: true})
        n[:title] = truncate_message((n[:taskType] + " #" + n[:taskId].to_s + ": " + n[:taskSubject]).squish, { length: 65, omission: "...", escape: false, addTruncatePrefix: true })
      end
    end

    respond_to do |format|
      format.json { render json: {count: getNotificationsForCurrentUserCountByStatus(AdvancedMessengerHelper::UNREAD), notifications: all_notifications}, status: 200 }
      format.html
    end
  end

  def read_briefly_notifications_count
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end

    respond_to do |format|
      format.json { render json: { count: getNotificationsForCurrentUserCountByStatus(AdvancedMessengerHelper::READ_BRIEFLY) }, status: 200 }
      format.html
    end
  end

  def ignore_all_unread_issues_notes
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end
    unread_issues_notifications = Journal.where("notes != '' AND notes IS NOT NULL AND read_by_users ILIKE ?", '%"' + User.current.id.to_s + "\":{\"read\":#{AdvancedMessengerHelper::UNREAD}%");
    ignore_all_unread_entities(unread_issues_notifications, method(:is_journal_visible))
  end

  def ignore_all_unread_issues_notes_for_an_issue
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end
    unread_issue_notifications = Journal.where("notes != '' AND notes IS NOT NULL AND journalized_id = ? AND read_by_users ILIKE ?", params[:issue_id], '%"' + User.current.id.to_s + "\":{\"read\":#{AdvancedMessengerHelper::UNREAD}%");
    ignore_all_unread_entities(unread_issue_notifications, method(:is_journal_visible))
  end

  def ignore_all_unread_forum_messages
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end
    unread_forum_messages = Message.where("read_by_users ILIKE ?", '%"' + User.current.id.to_s + "\":{\"read\":#{AdvancedMessengerHelper::UNREAD}%");
    ignore_all_unread_entities(unread_forum_messages, method(:is_message_visible))
  end

  def ignore_all_unread_forum_messages_for_a_topic
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end
    unread_messages_for_topic = Message.where("(id = ? OR parent_id = ?) AND read_by_users ILIKE ?", params[:topic_id], params[:topic_id], '%"' + User.current.id.to_s + "\":{\"read\":#{AdvancedMessengerHelper::UNREAD}%");
    ignore_all_unread_entities(unread_messages_for_topic, method(:is_message_visible))
  end

  # private helper method
  def ignore_all_unread_entities(unread_entities, is_visible)
    unread_entities.each_with_index do |unread_entity, index|
      if is_visible.call(unread_entity) 
        change_read_status(unread_entity, IGNORED)
      end
    end

    respond_to do |format|
      format.js {render inline: "location.reload();" }
    end
  end

  def mark_not_visible_journals_as_ignored_and_redirect
    unread_journals_for_issue = Journal.where("notes != '' AND notes IS NOT NULL AND journalized_id = ? AND read_by_users ILIKE ?", params[:issue_id], '%"' + User.current.id.to_s + "\":{\"read\":#{AdvancedMessengerHelper::UNREAD}%");
    mark_not_visible_entities_as_ignored(unread_journals_for_issue, method(:is_journal_visible))
    note_id = params[:note_id].to_s
    if go_to_read_status
      journal = first_journal_for_go_to(params[:issue_id], go_to_read_status)
      note_id = journal ? journal.indice.to_s : "-1"
      mark_as_read(Journal.find_by(id: journal.id)) if journal && mark_read?
    end
    redirect_to(note_id == "-1" ? "/issues/#{params[:issue_id]}" : "/issues/#{params[:issue_id]}#note-#{note_id}")
  end

  def mark_not_visible_messages_as_ignored_and_redirect
    unread_messages_for_topic = Message.where("(id = ? OR parent_id = ?) AND read_by_users ILIKE ?", params[:topic_id], params[:topic_id], '%"' + User.current.id.to_s + "\":{\"read\":#{AdvancedMessengerHelper::UNREAD}%");
    mark_not_visible_entities_as_ignored(unread_messages_for_topic, method(:is_message_visible))
    message_id = params[:unread_message_id].to_s
    page_number = params[:page_number].to_s
    if go_to_read_status
      topic = Message.find_by(id: params[:topic_id], parent_id: nil)
      topic_visible = topic && is_message_visible(topic)
      message_id, page_number = topic_visible ? getFirstMessageIdAndPageNumber(topic, go_to_read_status) : [-1, -1]
      message_id = message_id.to_s
      mark_as_read(getFirstMessage(topic, go_to_read_status)) if topic_visible && mark_read?
    end
    redirect_to(message_id == "-1" ? "/boards/#{params[:board_id]}/topics/#{params[:topic_id]}" : "/boards/#{params[:board_id]}/topics/#{params[:topic_id]}?page=#{page_number}#message-#{message_id}")
  end

  # private helper method
  def mark_not_visible_entities_as_ignored(entities, is_visible)
    entities.each do |entity|
      if !is_visible.call(entity)
        change_read_status(entity, IGNORED)
      end
    end
  end

  # private helper method
  # `?go_to=unread|read_briefly` => the target of the red/orange link is computed now, on click. @see MP_MyPageTad.feature_LUL_lazy_unread_link
  def go_to_read_status
    case params[:go_to]
    when "unread" then UNREAD
    when "read_briefly" then READ_BRIEFLY
    end
  end

  # private helper method
  # The first visible journal w/ read_status (from visible_journals_with_index, i.e. w/ `indice`). nil if none.
  # Redmine anchors (#note-N) use the position in the visible history (indice), not the journal PK.
  def first_journal_for_go_to(issue_id, read_status)
    issue = Issue.find_by(id: issue_id)
    return nil unless issue && issue.visible?
    journals = issue.visible_journals_with_index
    journal_id = read_status == UNREAD ? getUnreadJournalsStatus(journals)[0] : getFirstReadBrieflyNotification(journals, "id")
    journals.find { |j| j.id.to_s == journal_id.to_s }
  end

  # private helper method
  # `&mark_read=1` => the target of the go to is also marked as "Read". @see MP_MyPageTad.feature_DM_dev_mode
  def mark_read?
    params[:mark_read] == "1"
  end

  # private helper method
  # entity can be both journal or forum message
  def mark_as_read(entity)
    return if entity.nil? || entity.read_by_users.nil?
    read_by_users = JSON.parse(entity.read_by_users)
    set_current_user_new_read_collapsed_value(read_by_users, READ.to_s)
    entity.read_by_users = read_by_users.to_json
    entity.save
  end

  # private helper method
  # entity can be both journal or forum message
  def change_read_status(entity, status)
    read_by_users = JSON.parse(entity.read_by_users) 
    read_by_users[User.current.id.to_s]["read"] = status
    entity.read_by_users = read_by_users.to_json
    entity.save
  end

  def users_overview
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end

    # Default values
    @active_days = params[:active_days] || 30
    
    # Get users active in the last X days based on journal activity
    cutoff_date = @active_days.to_i.days.ago
    
    @active_users = User.joins("INNER JOIN journals ON users.id = journals.user_id")
                        .where("journals.created_on >= ? AND journals.notes IS NOT NULL AND journals.notes != ''", cutoff_date)
                        .where(status: 1) # Active users only
                        .group('users.id, users.firstname, users.lastname, users.login, users.status')
                        .select('users.id, users.firstname, users.lastname, users.login, users.status, MAX(journals.created_on) as last_activity')
                        .order('users.firstname ASC, users.lastname ASC')
    
    respond_to do |format|
      format.html
    end
  end

  def user_notifications
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end

    @user = User.find(params[:id])
    if @user.nil?
      render_404
      return
    end

    respond_to do |format|
      format.html
    end
  end

  # HTML of the notifications, for My page or "Notifications for user" (if `user_id`). Only the variant needed is rendered.
  # @see MP_MyPageTad.feature_AJX_render_only_needed_variant
  def notifications_content
    if !User.current.logged?
      Rails.logger.error("No logged in user")
      render_403
      return
    end

    user = params[:user_id].present? ? User.find_by(id: params[:user_id]) : User.current
    if user.nil?
      render_404
      return
    end

    # `issue_id` => only this issue and its subtasks. @see BottomRightPanelTad.feature_SN_show_notifications
    scope_issue = nil
    if params[:issue_id].present?
      scope_issue = Issue.find_by(id: params[:issue_id])
      if scope_issue.nil? || !scope_issue.visible?
        render_404
        return
      end
    end

    content = helpers.generate_notifications_content(user, params[:user_id].blank?,
                                                     as_table: params[:as_table] != "0",
                                                     group_by_projects: params[:group_by_projects] == "1",
                                                     show_all: params[:show_all] == "1",
                                                     scope_issue: scope_issue,
                                                     dev_mode: params[:user_id].blank? && User.current.admin?)
    render html: content, layout: false
  end
end

