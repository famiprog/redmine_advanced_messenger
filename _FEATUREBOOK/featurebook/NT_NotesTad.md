# Featurebook > NT_NotesTad.md
Go to [Featurebook > Index](FEATUREBOOK.md)

## TOC

* [`@Scenario` `feature_REC_recipients()`](#feature_REC_recipients)
* [`@Scenario` `feature_DET_details_popup()`](#feature_DET_details_popup)
* [`@Scenario` `feature_UNR_unread_received()`](#feature_UNR_unread_received)
* [`@Scenario` `feature_RD_mark_read()`](#feature_RD_mark_read)

## Scenarios

<a id="feature_REC_recipients"></a>
<table>
<tr><td> 

`@Scenario` `feature_REC_recipients()`<br />
</td></tr>
<tr><td>

Each note (or forum message) shows its recipients, i.e. the users that were notified. And for each of them, whether they have read it or not.

![whenDisplayed.png](../featurebook-img/NT_NotesTad/feature_REC_recipients/whenDisplayed.png)

In the image above, user CS wrote the note. It was sent to 3 other users. The people (cf. initials) in GREEN => they have read the note. The people in RED => they haven't read (yet).

NOTE: after writing a note, it's recommended to **take a look at the list of recipients**. Are they as expected?
* Maybe I was expecting to send the message also to e.g. user XY. But he/she **wasn't a Watcher**. Or I forgot to **mention** `@x.y`. Action: add watcher or mention, and send a new message.
* Maybe I **forgot to check** "private note", so the message was also sent to the clients. Action: edit the note and mark it private.

NOTE: everything working for issue notes also works for forum messages.

<details>
<summary>Technical note (click to expand)</summary>

We hooked into the notification mechanism of Redmine. When it tries to send an email => our code is invoked.

Mentioning someone (e.g. `@john.doe`) in a note does send an email to that person but:
* doesn't add him/her as a watcher,
* and uses a separate email sending mechanism (under the hood, in Redmine).

We did the necessary to capture such emails as well.
</details>
</td></tr>
</table>

<a id="feature_DET_details_popup"></a>
<table>
<tr><td> 

`@Scenario` `feature_DET_details_popup()`<br />
</td></tr>
<tr><td>

The "yellow callout" icon opens a popup w/ detailed info.

![whenClickOnDetails.png](../featurebook-img/NT_NotesTad/feature_DET_details_popup/whenClickOnDetails.png)

We see again the initials and status (color). Plus user name (clickable) and the time when the message was read. The time is relative, and hoverable for absolute time:

![hoverOnTime.png](../featurebook-img/NT_NotesTad/feature_DET_details_popup/hoverOnTime.png)
</td></tr>
</table>

<a id="feature_UNR_unread_received"></a>
<table>
<tr><td> 

`@Scenario` `feature_UNR_unread_received()`<br />
</td></tr>
<tr><td>

A note I received but haven't read yet has the status `Unread`, in red. The border of the note is red as well. The note is collapsed, and its text is hidden.

![whenReceivedNotRead.png](../featurebook-img/NT_NotesTad/feature_UNR_unread_received/whenReceivedNotRead.png)

The text is hidden on purpose: to force people to click, and acknowledge the reading of the message. W/o this, especially if the message is short, people might forget this action, hence erode the reliability of the tool.
</td></tr>
</table>

<a id="feature_RD_mark_read"></a>
<table>
<tr><td> 

`@Scenario` `feature_RD_mark_read()`<br />
</td></tr>
<tr><td>

Clicking on the "plus" sign (or choosing it from the dropdown) switches the status to `Read`, in green. The border of the note becomes green, and the note is expanded.

Looking at the first image again:

![whenDisplayed.png](../featurebook-img/NT_NotesTad/feature_RD_mark_read/whenDisplayed.png)

From now on, everybody will see that I have read the message, i.e. my initials will be in green.

NOTE: For an unread message, clicking on the "+" sign and switching to `Read` from the dropdown are equivalent. Usage suggests that using the "+" sign is more natural.
</td></tr>
</table>
