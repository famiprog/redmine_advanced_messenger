# Featurebook > BRP_BottomRightPanelTad.md
Go to [Featurebook > Index](FEATUREBOOK.md)

## TOC

* [`@Scenario` `feature_PNL_panel()`](#feature_PNL_panel)
* [`@Scenario` `feature_FGT_firstGoTo()`](#feature_FGT_firstGoTo)
* [`@Scenario` `feature_FMR_firstMarkRead()`](#feature_FMR_firstMarkRead)
* [`@Scenario` `feature_SN_show_notifications()`](#feature_SN_show_notifications)
* [`@Scenario` `feature_SOU_status_for_other_users()`](#feature_SOU_status_for_other_users)
* [`@Scenario` `feature_MAI_mark_all_ignored()`](#feature_MAI_mark_all_ignored)

## Scenarios

<a id="feature_PNL_panel"></a>
<table>
<tr><td> 

`@Scenario` `feature_PNL_panel()`<br />
</td></tr>
<tr><td>

On an issue (or forum) page, a panel is displayed in the bottom right corner. It shows the number of unread messages.
Red background if there are unread notes:

![cornerPanel.png](../featurebook-img/BRP_BottomRightPanelTad/feature_PNL_panel/cornerPanel.png)

Green if all notes are read:

![cornerPanelGreen.png](../featurebook-img/BRP_BottomRightPanelTad/feature_PNL_panel/cornerPanelGreen.png)

The panel is temporarily closeable via the "X" button (for cases when e.g. the popup disturbs because it covers some content). On page refresh, the popup will reappear.
</td></tr>
</table>

<a id="feature_FGT_firstGoTo"></a>
<table>
<tr><td> 

`@Scenario` `feature_FGT_firstGoTo()`<br />
</td></tr>
<tr><td>

![image.png](../featurebook-img/BRP_BottomRightPanelTad/feature_FGT_firstGoTo/image.png)

`First unread: Go to (CTRL+ALT+1)`. Link to the first unread note. I.e. the page scrolls to the first unread note.

This command appears only if the panel is red, i.e. there are unread notifications.

<details>
<summary>Technical note (click to expand)</summary>

Issues that have a lot of notes (and maybe some of them are collapsed and some not), may lead to imprecise "scroll to anchor". I.e. clicking on a link w/ an anchor (e.g. `https://.../issues/1234#note-117`), scrolls the page, but not precisely to the desired note.

We include a fix for this behavior. It uses a solution that is just a bit hacky. Hence we have an option (+ detailed description) to disable it, for the improbable case of issues that may appear in the future.

![fixScrollToAnchor.png](../featurebook-img/BRP_BottomRightPanelTad/feature_FGT_firstGoTo/fixScrollToAnchor.png)

NOTE: there is another factor that interferes w/ "scroll to anchor": the fact that Redmine uses `<img lazy ...>`. If you hit this case, please let us know. We have a fix for this as well, but it's in an internal Redmine plugin of ours.

</details>
</td></tr>
</table>

<a id="feature_FMR_firstMarkRead"></a>
<table>
<tr><td> 

`@Scenario` `feature_FMR_firstMarkRead()`<br />
</td></tr>
<tr><td>

`First unread: Mark as read (CTRL+ALT+2)`. 

Jumps to the first unread note. Like clicking on `First: go to`. Sets the status to `Read` (green). 

Puts the whole note w/ a yellow background that will fade out in 5 seconds. This is to visually show where the modification is made. 
Because w/o this, the user won't know exactly what was the note on which the action operated.

These steps are done in AJAX, so no full page refresh. However they need to be performed right away on click (or shortcut). 
And then start the communication w/ the server (which involves a small spinner and some latency). I.e. don't wait for server response to update the screen.
</td></tr>
</table>

<a id="feature_SN_show_notifications"></a>
<table>
<tr><td> 

`@Scenario` `feature_SN_show_notifications()`<br />
</td></tr>
<tr><td>

In the "actions" area, we have `Show notifications (this & children)`. This embeds on top of the page
the component originally available only in `My page`. But we filter: we show only current issue and children.

![image1.png](../featurebook-img/BRP_BottomRightPanelTad/feature_SN_show_notifications/image1.png)
![image2.png](../featurebook-img/BRP_BottomRightPanelTad/feature_SN_show_notifications/image2.png)
</td></tr>
</table>

<a id="feature_SOU_status_for_other_users"></a>
<table>
<tr><td> 

`@Scenario` `feature_SOU_status_for_other_users()`<br />
</td></tr>
<tr><td>

`Status for other users` (click or hover): a popup lists the users that have unread messages (and how many).

![cornerPanel_statusForOtherUsers.png](../featurebook-img/BRP_BottomRightPanelTad/feature_SOU_status_for_other_users/cornerPanel_statusForOtherUsers.png)
</td></tr>
</table>

<a id="feature_MAI_mark_all_ignored"></a>
<table>
<tr><td> 

`@Scenario` `feature_MAI_mark_all_ignored()`<br />
</td></tr>
<tr><td>

`Mark all unread as ignored`: after confirmation, all `Unread` (red) notes become `Ignored` (gray).

![cornerPanel_markIgnored.png](../featurebook-img/BRP_BottomRightPanelTad/feature_MAI_mark_all_ignored/cornerPanel_markIgnored.png)

This command appears only if the panel is red, i.e. there are unread notifications.
</td></tr>
</table>
