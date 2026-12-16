class ST_StatusesTad {

    /**
     * Each note has a `Status` dropdown, which shows the possible values (colored).
     *
     * @img statuses.png
     *
     * At any time, any status can be chosen. E.g. going back from `Read` to `Unread` is possible.
     *
     * Actually this might be a technique for reminding:
     * * I have read, but I cannot answer now;
     * * I switch back to `Unread`;
     * * later I will see it and elaborate a longer and precise answer.
     *
     * The `Read` and `Unread` statuses are illustrated in [NT_NotesTad.md](NT_NotesTad.md). Further we'll focus on the next statuses.
     */
    @Scenario
    feature_DD_dropdown() {
    }

    /**
     * `Read but collapsed`: the note is considered as read, so its color (border and dropdown) is green. But the "+"/"-" icon displays "+", and the
     * content is partially hidden: there is an explanatory message + a small portion of the note (unformatted).
     *
     * @img statusCollapsed.png
     *
     * This status is a tool to better **organize long discussion threads**. For other users, `Read` and `Read but collapsed` have the same meaning.
     *
     * The **"+"/"-"** button:
     * * on an `Unread` (red) or `Ignored` (gray) note: "+" expands it, and the status becomes `Read` (green);
     * * on a green note: it **toggles** between `Read` ("-" collapses) and `Read but collapsed` ("+" expands).
     */
    @Scenario
    feature_RBC_read_but_collapsed() {
    }

    /**
     * `Ignored`: the color (border and dropdown) is gray, and the note content is fully hidden.
     *
     * @img statusIgnored.png
     *
     * ## Some words about the use case behind `Ignored`
     *
     * This is a tool to decrement the "unread messages", w/o "lying" about having read the notes.
     *
     * The **read/unread** status should be **reliable**. Both for the reader (so that he/she knows what notifications he/she still needs to read), and for the writer (so that he/she knows who read the messages).
     *
     * As a reader, if I **won't read a message**, then I should mark it as `Ignored`. This helps to keep the reliability of the read/unread status. It doesn't matter why I want to explicitly ignore a message. E.g. someone else added me as watcher, so the topic doesn't interest me; or I come after a long absence and I want to "start fresh"; or etc.
     */
    @Scenario
    feature_IGN_ignored() {
    }

    /**
     * `Read briefly; to process fully later`: the color (border and dropdown) is orange, and the note is expanded.
     *
     * @img statusReadBriefly.png
     *
     * ## Some words about the use case behind `Read briefly; to process fully later`
     *
     * This tool helps you mark notes or messages you've briefly read so you can revisit and fully process them later. All the notes/messages marked with this status will appear on **My page**, grouped by two categories ("issues" or "forums")
     */
    @Scenario
    feature_RBL_read_briefly_later() {
    }

}
