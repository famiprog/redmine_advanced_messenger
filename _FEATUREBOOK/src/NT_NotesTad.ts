class NT_NotesTad {

    /**
     * Each note (or forum message) shows its recipients, i.e. the users that were notified. And for each of them, whether they have read it or not.
     *
     * @img whenDisplayed.png
     *
     * In the image above, user CS wrote the note. It was sent to 3 other users. The people (cf. initials) in GREEN => they have read the note. The people in RED => they haven't read (yet).
     *
     * NOTE: after writing a note, it's recommended to **take a look at the list of recipients**. Are they as expected?
     * * Maybe I was expecting to send the message also to e.g. user XY. But he/she **wasn't a Watcher**. Or I forgot to **mention** `@x.y`. Action: add watcher or mention, and send a new message.
     * * Maybe I **forgot to check** "private note", so the message was also sent to the clients. Action: edit the note and mark it private.
     *
     * NOTE: everything working for issue notes also works for forum messages.
     *
     * <details>
     * <summary>Technical note (click to expand)</summary>
     *
     * We hooked into the notification mechanism of Redmine. When it tries to send an email => our code is invoked.
     *
     * Mentioning someone (e.g. `@john.doe`) in a note does send an email to that person but:
     * * doesn't add him/her as a watcher,
     * * and uses a separate email sending mechanism (under the hood, in Redmine).
     *
     * We did the necessary to capture such emails as well.
     * </details>
     */
    @Scenario
    feature_REC_recipients() {
    }

    /**
     * The "yellow callout" icon opens a popup w/ detailed info.
     *
     * @img whenClickOnDetails.png
     *
     * We see again the initials and status (color). Plus user name (clickable) and the time when the message was read. The time is relative, and hoverable for absolute time:
     *
     * @img hoverOnTime.png
     */
    @Scenario
    feature_DET_details_popup() {
    }

    /**
     * A note I received but haven't read yet has the status `Unread`, in red. The border of the note is red as well. The note is collapsed, and its text is hidden.
     *
     * @img whenReceivedNotRead.png
     *
     * The text is hidden on purpose: to force people to click, and acknowledge the reading of the message. W/o this, especially if the message is short, people might forget this action, hence erode the reliability of the tool.
     */
    @Scenario
    feature_UNR_unread_received() {
    }

    /**
     * Clicking on the "plus" sign (or choosing it from the dropdown) switches the status to `Read`, in green. The border of the note becomes green, and the note is expanded.
     *
     * Looking at the first image again:
     *
     * @img whenDisplayed.png
     *
     * From now on, everybody will see that I have read the message, i.e. my initials will be in green.
     *
     * NOTE: For an unread message, clicking on the "+" sign and switching to `Read` from the dropdown are equivalent. Usage suggests that using the "+" sign is more natural.
     */
    @Scenario
    feature_RD_mark_read() {
    }

}
