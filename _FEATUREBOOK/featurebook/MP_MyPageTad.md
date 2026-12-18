# Featurebook > MP_MyPageTad.md
Go to [Featurebook > Index](FEATUREBOOK.md)

## TOC

* [`@Scenario` `feature_LST_list()`](#feature_LST_list)
* [`@Scenario` `feature_LD_lineDisplay()`](#feature_LD_lineDisplay)
* [`@Scenario` `feature_DAT_display_as_table()`](#feature_DAT_display_as_table)
* [`@Scenario` `feature_FU_filter_users()`](#feature_FU_filter_users)
* [`@Scenario` `feature_PAG_pagination()`](#feature_PAG_pagination)
* [`@Scenario` `feature_DM_dev_mode()`](#feature_DM_dev_mode)

## Scenarios

<a id="feature_LST_list"></a>
<table>
<tr><td> 

`@Scenario` `feature_LST_list()`<br />
</td></tr>
<tr><td>

`My page` lists the issues and forum posts that have unread (or "read briefly") notes: number of such notes + title.
Each entry links to the first unread note/message. Most recent on top.

![myPage.png](../featurebook-img/MP_MyPageTad/feature_LST_list/myPage.png)

See below for details re. the format of a line, display as table, filters etc.
</td></tr>
</table>

<a id="feature_LD_lineDisplay"></a>
<table>
<tr><td> 

`@Scenario` `feature_LD_lineDisplay()`<br />
</td></tr>
<tr><td>

![image.png](../featurebook-img/MP_MyPageTad/feature_LD_lineDisplay/image.png)

Format, e.g.:

```
(1) #1234 Task title - Project by User, 29 minutes ago
```
Format, spec:

```
(unreadNotes) #taskNumber taskSubject - projectName by userName, date
```

* `(unreadNotes)` - bold, link to the issue, scrolled to the latest unread message. Useful when the conversation is fresh, and I want to see directly the latest message (and maybe also reply).
  * red or orange (for the "to process later" variants). The color is different to communicate to the user the fact that there are in fact 2 links, and not one. Hence avoiding to "hide" the feature.
* `#taskNumber taskSubject` - bold, link to the issue; **almost like a** normal link. Useful when I want to have a glimpse of the issue title and description. Then I would use the action `Go to first` or manually scroll. There are a lot of notifications of type "new issue added". This link is perfect for this case.
* `projectName` - link to project
* `userName` - gray, link to the user
* `date` - gray, standard Redmine date rendering (e.g. 15 days ago; on hover => absolute date)

## Explanation for **almost like a** normal link from above.

### Use case

I write a note. Users A and B are notified. I make the note private, and now only user A has the rights to see it.

However, B still sees the link unread note in `My page`. (and on click, he/she is redirected to the issues w/ maybe 0 unread messages)

### Action

When the user clicks an the link (the red or blue), then the system:
  * sees that there are no permissions for that note
  * so it marks the note as "ignored"/gray
  * and even if the link was the red one (i.e. go to the unread notif), the "normal" issue is shown, w/o redirect-to-anchor

### Why this lazy approach?

Lazy i.e. there is the initial phase which is "a bit wrong". But it "self heals" on first click.

For simplicity. An initial version would try to keep the things synchronized. But it was more code. And besides, there are other
scenarios where: at t0 I see note 123. At t1, I don't see it any more. E.g. the permissions for the user are updated.
</td></tr>
</table>

<a id="feature_DAT_display_as_table"></a>
<table>
<tr><td> 

`@Scenario` `feature_DAT_display_as_table()`<br />
</td></tr>
<tr><td>

![image.png](../featurebook-img/MP_MyPageTad/feature_DAT_display_as_table/image.png)

In the header, there is a checkbox `Display as table`. Default = true. It's state is saved in local storage,
similar to other stuff in the header (e.g. `Group by projects`). This controls whether the display is done
via this feature, or via the legacy method (lines w/ elements w/ different formatting).

The table uses the standard Redmine table visuals. W/ columns: `Unread`, `#`, `Project`, `Subject`, `Tracker`, `Status`, `Last note by`, `Last note at`.
Formatting (bold, red, etc.) is reused from the legacy method.

## Multi column sort

There is a header that shows e.g. `Sort by: Tracker, Subject | Add | Remove`. This means we have a 2
criteria sort. Client side. Stored in local storage.

Clicking on column header adjusts the latest criteria (e.g. `Subject`): ASC or DESC. Or move criteria to another column.

`Add` adds a new criteria/level, defaulting to `Last note at`. `Remove` removes the latest criteria/level.

The default sort is by `Last note at`, DESC.

## Other details
- **Table + Group by projects:** you get one table per project, each under its project heading.
- **Forum topics:** `Tracker` and `Status` are left empty, since topics have neither.
- **Moving a criterion:** if the column you click is already used by an earlier criterion, that earlier one is removed.
- **Default direction:** when a criterion moves to `Unread` or `Last note at` it starts DESC. Other columns start ASC.
</td></tr>
</table>

<a id="feature_FU_filter_users"></a>
<table>
<tr><td> 

`@Scenario` `feature_FU_filter_users()`<br />
</td></tr>
<tr><td>

![image.png](../featurebook-img/MP_MyPageTad/feature_FU_filter_users/image.png)

The header shows a checkbox: `Filter users`. On click, a new line appears in the header:

* Combobox: `Hide (if all notifications match ...)` / `Show (if at least one notification matches ...)`
* "... users w/ logins %like% (use , for multiple values):"
* Textbox

Use cases are around our bot users:
* "show" `email` => I see all tasks of type email
* "hide" `bot...` e.g. for reminders => Hide where all notifications are from `bot...`; if mix bot/human: show
</td></tr>
</table>

<a id="feature_PAG_pagination"></a>
<table>
<tr><td> 

`@Scenario` `feature_PAG_pagination()`<br />
</td></tr>
<tr><td>

There is a setting = `Max issues for initial display`. Default = 50. If there are more issues
than this number, then there is a button at the bottom of them = `Show all`. On press: everything
is loaded.

If the setting = nothing => always show all.

If filters are enabled, this pagination/limit is disabled. Otherwise it's a pitfall. People would 
type and maybe forget that there is stuff hidden.

![image1.png](../featurebook-img/MP_MyPageTad/feature_PAG_pagination/image1.png)
![image2.png](../featurebook-img/MP_MyPageTad/feature_PAG_pagination/image2.png)
</td></tr>
</table>

<a id="feature_DM_dev_mode"></a>
<table>
<tr><td> 

`@Scenario` `feature_DM_dev_mode()`<br />
</td></tr>
<tr><td>

If user is admin, there is a checkbox `Dev mode`. On click, things appear underneath. Like for the filter; like an invisible
drawer.

Actions:

### Go to first and mark "Read"

Checkbox. W/ icon. When enabled, before the name of the issue, the same icon appears. On hover: tooltip like the name
of the action.

On click, behaves like the "red" link. I.e. go to first unread. But additionally, it is also marked as read.
</td></tr>
</table>
