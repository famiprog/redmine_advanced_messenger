# Featurebook > EML_EmailNotificationsTad.md
Go to [Featurebook > Index](FEATUREBOOK.md)

## TOC

* [`@Scenario` `feature_TSR_teaser()`](#feature_TSR_teaser)
* [`@Scenario` `feature_WN_whole_note()`](#feature_WN_whole_note)
* [`@Scenario` `feature_EXR_exclude_roles()`](#feature_EXR_exclude_roles)
* [`@Scenario` `feature_NER_no_excluded_roles()`](#feature_NER_no_excluded_roles)

## Scenarios

<a id="feature_TSR_teaser"></a>
<table>
<tr><td> 

`@Scenario` `feature_TSR_teaser()`<br />
</td></tr>
<tr><td>

Setting `Notification mail content` = `Teaser`: the email contains only a short teaser text (100 characters) instead of the full note.

![notificationMailExample.png](../featurebook-img/EML_EmailNotificationsTad/feature_TSR_teaser/notificationMailExample.png)
![notificationMailContentSetting.png](../featurebook-img/EML_EmailNotificationsTad/feature_TSR_teaser/notificationMailContentSetting.png)
</td></tr>
</table>

<a id="feature_WN_whole_note"></a>
<table>
<tr><td> 

`@Scenario` `feature_WN_whole_note()`<br />
</td></tr>
<tr><td>

Setting `Notification mail content` = `Whole note`: the email contains the full content of the note.

![notificationMailContentOptions.png](../featurebook-img/EML_EmailNotificationsTad/feature_WN_whole_note/notificationMailContentOptions.png)
</td></tr>
</table>

<a id="feature_EXR_exclude_roles"></a>
<table>
<tr><td> 

`@Scenario` `feature_EXR_exclude_roles()`<br />
</td></tr>
<tr><td>

Setting `Select roles to exclude from email notifications`: a user that has (in the project) one of the selected roles
doesn't receive emails for the notifications handled by Redmine Advanced Messenger.

![selectRolesToExcludeFromEmailNotificationsSetting.png](../featurebook-img/EML_EmailNotificationsTad/feature_EXR_exclude_roles/selectRolesToExcludeFromEmailNotificationsSetting.png)
</td></tr>
</table>

<a id="feature_NER_no_excluded_roles"></a>
<table>
<tr><td> 

`@Scenario` `feature_NER_no_excluded_roles()`<br />
</td></tr>
<tr><td>

If no role is selected in the setting above, then all users receive the email notifications, regardless of their roles.

![selectRolesToExcludeFromEmailNotificationsOptions.png](../featurebook-img/EML_EmailNotificationsTad/feature_NER_no_excluded_roles/selectRolesToExcludeFromEmailNotificationsOptions.png)
</td></tr>
</table>
