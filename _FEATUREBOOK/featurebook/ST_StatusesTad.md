# Featurebook > ST_StatusesTad.md
Go to [Featurebook > Index](FEATUREBOOK.md)

## TOC

* [`@Scenario` `feature_DD_dropdown()`](#feature_DD_dropdown)
* [`@Scenario` `feature_RBC_read_but_collapsed()`](#feature_RBC_read_but_collapsed)
* [`@Scenario` `feature_IGN_ignored()`](#feature_IGN_ignored)
* [`@Scenario` `feature_RBL_read_briefly_later()`](#feature_RBL_read_briefly_later)

## Scenarios

<a id="feature_DD_dropdown"></a>
<table>
<tr><td> 

`@Scenario` `feature_DD_dropdown()`<br />
</td></tr>
<tr><td>

Each note has a `Status` dropdown, which shows the possible values (colored).

![statuses.png](../featurebook-img/ST_StatusesTad/feature_DD_dropdown/statuses.png)

At any time, any status can be chosen. E.g. going back from `Read` to `Unread` is possible.

Actually this might be a technique for reminding:
* I have read, but I cannot answer now;
* I switch back to `Unread`;
* later I will see it and elaborate a longer and precise answer.

The `Read` and `Unread` statuses are illustrated in [NT_NotesTad.md](NT_NotesTad.md). Further we'll focus on the next statuses.
</td></tr>
</table>

<a id="feature_RBC_read_but_collapsed"></a>
<table>
<tr><td> 

`@Scenario` `feature_RBC_read_but_collapsed()`<br />
</td></tr>
<tr><td>

`Read but collapsed`: the note is considered as read, so its color (border and dropdown) is green. But the "+"/"-" icon displays "+", and the
content is partially hidden: there is an explanatory message + a small portion of the note (unformatted).

![statusCollapsed.png](../featurebook-img/ST_StatusesTad/feature_RBC_read_but_collapsed/statusCollapsed.png)

This status is a tool to better **organize long discussion threads**. For other users, `Read` and `Read but collapsed` have the same meaning.

The **"+"/"-"** button:
* on an `Unread` (red) or `Ignored` (gray) note: "+" expands it, and the status becomes `Read` (green);
* on a green note: it **toggles** between `Read` ("-" collapses) and `Read but collapsed` ("+" expands).
</td></tr>
</table>

<a id="feature_IGN_ignored"></a>
<table>
<tr><td> 

`@Scenario` `feature_IGN_ignored()`<br />
</td></tr>
<tr><td>

`Ignored`: the color (border and dropdown) is gray, and the note content is fully hidden.

![statusIgnored.png](../featurebook-img/ST_StatusesTad/feature_IGN_ignored/statusIgnored.png)

## Some words about the use case behind `Ignored`

This is a tool to decrement the "unread messages", w/o "lying" about having read the notes.

The **read/unread** status should be **reliable**. Both for the reader (so that he/she knows what notifications he/she still needs to read), and for the writer (so that he/she knows who read the messages).

As a reader, if I **won't read a message**, then I should mark it as `Ignored`. This helps to keep the reliability of the read/unread status. It doesn't matter why I want to explicitly ignore a message. E.g. someone else added me as watcher, so the topic doesn't interest me; or I come after a long absence and I want to "start fresh"; or etc.
</td></tr>
</table>

<a id="feature_RBL_read_briefly_later"></a>
<table>
<tr><td> 

`@Scenario` `feature_RBL_read_briefly_later()`<br />
</td></tr>
<tr><td>

`Read briefly; to process fully later`: the color (border and dropdown) is orange, and the note is expanded.

![statusReadBriefly.png](../featurebook-img/ST_StatusesTad/feature_RBL_read_briefly_later/statusReadBriefly.png)

## Some words about the use case behind `Read briefly; to process fully later`

This tool helps you mark notes or messages you've briefly read so you can revisit and fully process them later. All the notes/messages marked with this status will appear on **My page**, grouped by two categories ("issues" or "forums")
</td></tr>
</table>
