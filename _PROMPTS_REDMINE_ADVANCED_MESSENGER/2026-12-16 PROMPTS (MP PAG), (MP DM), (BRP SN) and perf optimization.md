> **@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#95**  i have sometimes a lot of notifications; e.g. after a holiday; it takes some time to consume them all; so a lot of notifications are loaded. Hence perf issus, a lot of screen used, etc.
>
> I propose to load by default a limited amount. W/ a button maybe for more or all the rest
>
> what kind of limitation suits the current architecture? e.g. say "show only 50 tasks" => that condition goes to the DB, hence fewer requests?
>
> **File refs**
>
> *@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#95*
> ```
>     feature_PAG_pagination() {
> ```

> So step one gets e.g. 1000 notes
>
> step 2 does: for each note: get all the journals? why? is it ok performance wise?

> so the retrieval of all journals for one task is only to count the link for the red link (which is kind of deprecated). I could remove this feature. But you say that we can keep it, and calculate on click.
>
> And w/ this we get rid of "get all journals for each task". I understood correctly?

> yes

> i find bad that always a big page is rendered, and based on client options, sections are hidden or not;
>
> I propose: the options: group by projects, display as table: to be sent by the page to the server. And then we render only what's needed.
>
> I understand that for "group by project" there even a new set of sqls that runs always.
>
> what do you think about this?
>
> I see an issue: the PWA. (until now) not very friendly to having a query string (that would help w/ the plan "tell the server about the params at screen"). the params are known in local storage; ideas/solutions?

> ok

> and the refresh, for PWA: how it works? refresh all the page? or only the ajax part for notifications?

> **@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#143-151**  implement
>
> **File refs**
>
> *@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#143-151*
> ```
>     /**
>      * There is a setting = `Max issues for initial display`. Default = 50. If there are more issues
>      * than this number, then there is a button at the bottom of them = `Show all`. On press: everything
>      * is loaded.
>      * 
>      * If the setting = nothing => always show all.
>      */
>     @Scenario
>     feature_PAG_pagination() {
> ```

> on refresh automatically in pwa: the setting "show all" is kept?

> **@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#149-151**  spec changed
>
> **File refs**
>
> *@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#149-151*
> ```
>      * 
>      * If filters are enabled, this pagination/limit is disabled. Otherwise it's a pitfall. People would 
>      * type and maybe forget that there is stuff hidden.
> ```

> **@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/BottomRightPanelTad.ts#28-29**  discussions or perf concerns? if not: implement
>
> **File refs**
>
> *@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/BottomRightPanelTad.ts#28-29*
> ```
>      * In the "actions" area, we have `Show notifications (this & children)`. This embeds on top of the page
>      * the component originally available only in `My page`. But we filter: we show only current issue and children.
> ```

> **@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#182**  implement
>
> **File refs**
>
> *@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#182*
> ```
>     feature_DM_dev_mode() {
> ```

> **@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/BottomRightPanelTad.ts#53**  implement
>
> **File refs**
>
> *@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/BottomRightPanelTad.ts#53*
> ```
>     feature_SC_on_sidebar_collapse() {
> ```

> finished?

> undo; this is not what was wanted; 
>
> there is a bug: if the sidebar is collapsed => the size of our panel is too small; it's ugly; it seems that somehow the size of the panel depends on the sidebar; hence when collapse => issues. IMAGE 
>
> and this is how it looks nomal IMAGE

> **@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/BottomRightPanelTad.ts#32** 
>
> the icon of this action is ok; but you reused the one from "Status for other users". For that, change the icon; something already existing in Redmine related to user/users
>
> **File refs**
>
> *@/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/BottomRightPanelTad.ts#32*
> ```
>     feature_SN_show_notifications() {
> ```

> **@/home/poweruser/git/_redmine/redmine_advanced_messenger/config/locales/en.yml#28**  double checking: data for messages is retrieved via ajax only on click the action? so 0 cost for a normal load of the page?
>
> **File refs**
>
> *@/home/poweruser/git/_redmine/redmine_advanced_messenger/config/locales/en.yml#28*
> ```
>   notifications_dialog_hide_notifications: "Hide notifications (this & children)"
> ```

> cf /home/poweruser/git/react-timeline-10000/package.json generate-featurebook-ts, husky

> @/home/poweruser/git/_redmine/redmine_advanced_messenger/package.json & friends should be in @/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK

