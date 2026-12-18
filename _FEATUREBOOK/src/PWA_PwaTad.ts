class PWA_PwaTad {

    /**
     * This plugin transforms Redmine into a PWA (Progressive Web Application). I.e. it can be installed in the OS just like a native application.
     * The popular browsers support PWAs; they show an "Install" icon.
     *
     * @img pwa1.png
     * @img pwa2.png
     * @img pwa3.png
     * @img pwa4.png
     *
     * HINT: right click on the taskbar icon > "Pin".
     */
    @Scenario
    feature_INS_install() {
    }

    /**
     * When installed, the taskbar icon shows a badge w/ the number of unread messages. It is periodically refreshed.
     *
     * @img pwa3.png
     *
     * Thanks to this feature, we enable near real time communication capabilities. I.e. communicating via Redmine notes is as using a messenger app.
     */
    @Scenario
    feature_BDG_badge() {
    }

    /**
     * The app is considered in "kiosK" mode. Links are opened in the OS browser. The app itself always shows `My page`.
     *
     * <details>
     * <summary>Technical note (click to expand)</summary>
     *
     * * Opening in the browser: as there isn't native functionality to support this use case, we use the hack: we intercept navigation events. We "prevent default" and direct the link to new window.
     * * Always `My page`: for most cases, we should be covered by the above. And there is also a timer that periodically checks that we are still on `My page`. And if not => redirect.
     *
     * </details>
     */
    @Scenario
    feature_LNK_links_kiosk() {
    }

    /**
     * When installed, a new unread note/message triggers an OS notification.
     *
     * @img notification.png
     */
    @Scenario
    feature_NTF_notification() {
    }

    /**
     * Clicking on the notification opens a new browser tab, directly on that note/message.
     */
    @Scenario
    feature_NTC_notification_click() {
    }

}
