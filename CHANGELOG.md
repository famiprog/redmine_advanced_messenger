## Unreleased

## 1.10.0

* [Featurebook PWA_PwaTad](_FEATUREBOOK/featurebook/PWA_PwaTad.md#feature_LNK_links_kiosk)
  * (PWA) The service worker updates are applied right away after a deploy (`skipWaiting()` + `clients.claim()`), w/o needing to close all the PWA windows / `My page` tabs
  * (PWA/LNK) feature_LNK_links_kiosk
  * Fixed: some links (e.g. clicks on an icon inside a link, `href="#"` toggles, ajax links, forms) were not handled correctly in kiosk mode
* [Featurebook ST_StatusesTad](_FEATUREBOOK/featurebook/ST_StatusesTad.md#feature_RBC_read_but_collapsed)
  * (ST/RBC) feature_RBC_read_but_collapsed
  * Fixed: collapsing a note left visible the text after a code block
* [Featurebook MP_MyPageTad](_FEATUREBOOK/featurebook/MP_MyPageTad.md#feature_FU_filter_users)
  * (MP/FU) feature_FU_filter_users
  * Changed: `Hide` now hides an issue only if ALL its notifications match (e.g. `bot`: only-bot issues are hidden, a mix bot/human remains visible)
* (BRP/SN) Fixed: Redmine's sticky header didn't disappear any more if "show notifications"

## 1.9.0

* [Featurebook](_FEATUREBOOK/featurebook/MP_MyPageTad.md#feature_PAG_pagination) -`(MP/PAG)` `feature_PAG_pagination`
* [Featurebook](_FEATUREBOOK/featurebook/MP_MyPageTad.md#feature_DM_dev_mode) - `(MP/DM)` `feature_DM_dev_mode`
* [Featurebook](_FEATUREBOOK/featurebook/BRP_BottomRightPanelTad.md#feature_SN_show_notifications) - `(BRP/SN)`, `feature_SN_show_notifications`
* Fixed: the bottom right panel was too narrow when the Redmine sidebar is collapsed
* Fixed: the orange link ("read briefly") of an issue was broken when the note was no longer visible
* Fixed: big optimization. `My page` no longer loads the full history of each listed issue/topic. Loads the notifications via AJAX, rendering only the variant needed (table/lines, grouped by projects or not)

## 1.8.1

Fixed email notifications not sent for issue updates that change a custom field (NoMethodError format_value in Mailer)
Redmine 7.0: the red left border of the private notes is no longer hidden by the panel border

## 1.8.0

Redmine 7.0 compatibility
Requires Redmine >= 6.0 (Redmine 5.1 is no longer supported)

## 1.7.1

Redmine 6.0 API compatibility.

## 1.7.0

Redmine 6.0 compatibility.

## 1.6.0

* [MyPageTad.md](_FEATUREBOOK/featurebook/MyPageTad.md) - `feature_DAT_display_as_table`, `feature_FU_filter_users`

## 1.5.1

* Fixed: For the case: user had rights to see an unread note, but now he/she doesn't have. The red link was broken.
* For the same case, the blue link now performs the silent "mark as ignored".

## 1.5.0

* [MyPageTad.md](./_FEATUREBOOK/featurebook/MyPageTad.md) - The link is split in 2: one towards the last unread notification (so w/ auto scroll); one towards the issue (w/o auto scroll).
* [BottomRightPanelTad.md](./_FEATUREBOOK/featurebook/BottomRightPanelTad.md) - Existing action action = `First unread: Go to` has shortcut. New action = `First unread: Mark as read`; w/ shortcut.

## 1.4.1

* [More precise interception of recipients](https://github.com/famiprog/redmine_advanced_messenger/pull/52)
* [Top/right corner > Unread notifications count: removed periodic refresh](https://github.com/famiprog/redmine_advanced_messenger/commit/7abc90ec99c9bef649e3eab0f1abdfb683b0bdf4)

## 1.4.0

* [In My Page, Users Overview mode](https://github.com/famiprog/redmine_advanced_messenger/pull/51)

## 1.3.7

* [In My Page, show project name for each issue. "Group by projects" mode](https://github.com/famiprog/redmine_advanced_messenger/pull/50)

## 1.3.6

* [Refreshing PWA when new status: Read briefly; to process fully later is changed](https://github.com/famiprog/redmine_advanced_messenger/pull/49)

## 1.3.5

* [New status: Read briefly; to process fully later](https://github.com/famiprog/redmine_advanced_messenger/pull/48)

## 1.3.4

* [Notifcation teaser / exceptions](https://github.com/famiprog/redmine_advanced_messenger/pull/43)

## 1.3.3

* [Performance improvement: remove the filtering of private notifications and instead mark them as ignored when they are clicked](https://github.com/famiprog/redmine_advanced_messenger/pull/41)

## v1.3.2

* [Add "Open message" and  "Mark as read (comment optional)" actions to notification](https://github.com/famiprog/redmine_advanced_messenger/pull/42)

## v1.3.1

* [Don't send emails for notifications intercepted by Redmine Advanced Messenger, based on roles](https://github.com/famiprog/redmine_advanced_messenger/pull/28)
* [Add option to send either a teaser or the whole note in notification emails](https://github.com/famiprog/redmine_advanced_messenger/pull/31)
* [Remove private note notifications for users without permission to view them](https://github.com/famiprog/redmine_advanced_messenger/pull/32)
* [The Redmine Advanced Messenger popup for non-existent issues/forums has been fixed and will no longer appear](https://github.com/famiprog/redmine_advanced_messenger/pull/30)
* [Enhancements to notification and link handling in My Page and PWA](https://github.com/famiprog/redmine_advanced_messenger/pull/34)
* [The name has been standardized as "Redmine Advanced Messenger" throughout all references.](https://github.com/famiprog/redmine_advanced_messenger/pull/29)

## v1.3.0

* [Redmine is now a PWA. It can be installed, hence enabling near real time communication](https://github.com/famiprog/redmine_advanced_messenger/pull/24). [PR](https://github.com/famiprog/redmine_advanced_messenger/pull/25), [PR](https://github.com/famiprog/redmine_advanced_messenger/pull/26), [PR](https://github.com/famiprog/redmine_advanced_messenger/pull/27) 
