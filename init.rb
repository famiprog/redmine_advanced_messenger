Redmine::Plugin.register :redmine_advanced_messenger do
  require File.expand_path('lib/advanced_messenger_common', __dir__)
  require File.expand_path('lib/advanced_messenger_hook_listener', __dir__)

  name 'Redmine Advanced Messenger'
  author 'famiprog'
  description 'For detailed documentation see the link below.'
  version '1.10.0'
  # sprite_icon (SVG icons) is used => Redmine >= 6.0
  requires_redmine version_or_higher: '6.0.0'
  url 'https://github.com/famiprog/redmine-advanced-messenger'
  author_url 'https://github.com/famiprog'

  # default values for settings, and its render
  # Note: default values appear only when there are no settings saved in db.
  settings :default => {'empty' => true, 
                        :show_unread_notifications => '1', 
                        :disable_fix_for_scroll_to_anchor => '0',
                        :unread_notifications_update_interval => 60,
                        :max_issues_initial_display => 50,
                        :notifications_mail_option => 'teaser',
                        :user_excepted_from_the_teaser_process_option => [],
                        :roles_not_sent_email => [] }, 
            :partial => 'settings/advanced_messenger_settings'

  # need the helper to be available in _issue_notifications.html.erb 
  if Rails.version > '6.0' # Redmine 5.0
    Rails.application.config.after_initialize do
      # this is to expose helper methods to the hook class as they are used inside the controller hooks
      Redmine::Hook::Helper.include AdvancedMessengerHelper
      IssuesController.send(:include, AdvancedMessengerIssuesControllerPatch)
      MessagesController.send(:include, AdvancedMessengerMessagesControllerPatch)
	end
  else
    Rails.configuration.to_prepare do
      Redmine::Hook::Helper.include AdvancedMessengerHelper
    end
  end

  Mailer.send(:include, Patches::AdvancedMessengerMailerPatch)
end
