# Featurebook > BRP_BottomRightPanelTad.md
Go to [Featurebook > Index](FEATUREBOOK.md)

## TOC

* [`@Scenario` `feature_FGT_firstGoTo()`](#feature_FGT_firstGoTo)
* [`@Scenario` `feature_FMR_firstMarkRead()`](#feature_FMR_firstMarkRead)
* [`@Scenario` `feature_SN_show_notifications()`](#feature_SN_show_notifications)

## Scenarios

<a id="feature_FGT_firstGoTo"></a>
<table>
<tr><td> 

`@Scenario` `feature_FGT_firstGoTo()`<br />
</td></tr>
<tr><td>

![image.png](../featurebook-img/BRP_BottomRightPanelTad/feature_FGT_firstGoTo/image.png)

`First unread: Go to (CTRL+ALT+1)`. Link to the first unread note.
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
