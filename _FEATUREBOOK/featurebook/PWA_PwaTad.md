# Featurebook > PWA_PwaTad.md
Go to [Featurebook > Index](FEATUREBOOK.md)

## TOC

* [`@Scenario` `feature_INS_install()`](#feature_INS_install)
* [`@Scenario` `feature_BDG_badge()`](#feature_BDG_badge)
* [`@Scenario` `feature_LNK_links_kiosk()`](#feature_LNK_links_kiosk)
* [`@Scenario` `feature_NTF_notification()`](#feature_NTF_notification)
* [`@Scenario` `feature_NTC_notification_click()`](#feature_NTC_notification_click)

## Scenarios

<a id="feature_INS_install"></a>
<table>
<tr><td> 

`@Scenario` `feature_INS_install()`<br />
</td></tr>
<tr><td>

This plugin transforms Redmine into a PWA (Progressive Web Application). I.e. it can be installed in the OS just like a native application.
The popular browsers support PWAs; they show an "Install" icon.

![pwa1.png](../featurebook-img/PWA_PwaTad/feature_INS_install/pwa1.png)
![pwa2.png](../featurebook-img/PWA_PwaTad/feature_INS_install/pwa2.png)
![pwa3.png](../featurebook-img/PWA_PwaTad/feature_INS_install/pwa3.png)
![pwa4.png](../featurebook-img/PWA_PwaTad/feature_INS_install/pwa4.png)

HINT: right click on the taskbar icon > "Pin".
</td></tr>
</table>

<a id="feature_BDG_badge"></a>
<table>
<tr><td> 

`@Scenario` `feature_BDG_badge()`<br />
</td></tr>
<tr><td>

When installed, the taskbar icon shows a badge w/ the number of unread messages. It is periodically refreshed.

![pwa3.png](../featurebook-img/PWA_PwaTad/feature_BDG_badge/pwa3.png)

Thanks to this feature, we enable near real time communication capabilities. I.e. communicating via Redmine notes is as using a messenger app.
</td></tr>
</table>

<a id="feature_LNK_links_kiosk"></a>
<table>
<tr><td> 

`@Scenario` `feature_LNK_links_kiosk()`<br />
</td></tr>
<tr><td>

The app is considered in "kiosK" mode. Links are opened in the OS browser. The app itself always shows `My page`.

<details>
<summary>Technical note (click to expand)</summary>

* Opening in the browser: as there isn't native functionality to support this use case, we use the hack: we intercept navigation events. We "prevent default" and direct the link to new window.
* Always `My page`: for most cases, we should be covered by the above. And there is also a timer that periodically checks that we are still on `My page`. And if not => redirect.

</details>
</td></tr>
</table>

<a id="feature_NTF_notification"></a>
<table>
<tr><td> 

`@Scenario` `feature_NTF_notification()`<br />
</td></tr>
<tr><td>

When installed, a new unread note/message triggers an OS notification.

![notification.png](../featurebook-img/PWA_PwaTad/feature_NTF_notification/notification.png)
</td></tr>
</table>

<a id="feature_NTC_notification_click"></a>
<table>
<tr><td> 

`@Scenario` `feature_NTC_notification_click()`<br />
</td></tr>
<tr><td>

Clicking on the notification opens a new browser tab, directly on that note/message.
</td></tr>
</table>
