class EML_EmailNotificationsTad {

    /**
     * Setting `Notification mail content` = `Teaser`: the email contains only a short teaser text (100 characters) instead of the full note.
     *
     * @img notificationMailExample.png
     * @img notificationMailContentSetting.png
     */
    @Scenario
    feature_TSR_teaser() {
    }

    /**
     * Setting `Notification mail content` = `Whole note`: the email contains the full content of the note.
     *
     * @img notificationMailContentOptions.png
     */
    @Scenario
    feature_WN_whole_note() {
    }

    /**
     * Setting `Select roles to exclude from email notifications`: a user that has (in the project) one of the selected roles
     * doesn't receive emails for the notifications handled by Redmine Advanced Messenger.
     *
     * @img selectRolesToExcludeFromEmailNotificationsSetting.png
     */
    @Scenario
    feature_EXR_exclude_roles() {
    }

    /**
     * If no role is selected in the setting above, then all users receive the email notifications, regardless of their roles.
     *
     * @img selectRolesToExcludeFromEmailNotificationsOptions.png
     */
    @Scenario
    feature_NER_no_excluded_roles() {
    }

}
