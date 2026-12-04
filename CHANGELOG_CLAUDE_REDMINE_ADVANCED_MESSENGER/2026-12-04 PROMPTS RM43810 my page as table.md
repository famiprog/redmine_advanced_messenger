> @/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#70  please implement

> In the "Sort by", don't display the asc/desc arrows
>
> @/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#65  spec changed

> I need to ignore some users; I mean not only the last user; if there are 3 notifications by A, A, B, I want also A to be "seen" even if he is not the last one that commented.
>
> would such an filter be heavy or OK? I mean sql stand point?

> implement like this: @/home/poweruser/git/_redmine/redmine_advanced_messenger/_FEATUREBOOK/src/MyPageTad.ts#87 
>
> Move "Display as table" first

> so the new sql is actually better?

<details>

Not really. It's about the same, and the difference is too small to notice either way.

**Before:** only the last note's user was loaded, with one small `users` query per row. Rails caches identical queries within a page load, so the real number was about one query per distinct "last note" author.

**After:** each unread-notes query preloads the authors of all its notes in one extra query (`SELECT … FROM users WHERE id IN (…)`). The page runs that unread-notes query 8 times: 4 sections, each grouped once by issue and once by project. So that's 8 small preload queries, and the per-row user lookups are gone.

| Case | Comparison |
|---|---|
| Many rows with many different authors | New is slightly better: many tiny queries become 8 |
| Few rows or few authors | Roughly equal, sometimes a couple of queries more |

**What actually costs time on this page (none of it changed):**
1. **The `read_by_users ILIKE '%"<id>":{"read":0%'` search:** it can't use a normal index, so each run scans the journals or messages table. It runs 8 times for the lists plus the header counter.
2. **The grouping work done twice:** each section's notes are fetched and grouped once by issue and once by project, which doubles the scans above.
3. **One-query-per-row lookups that remain:** each row's issue or topic, and then its project, tracker and status, are still loaded one row at a time.
4. **The "first unread" link (`get_link`):** for each issue it loads the issue's visible notes (`visible_journals_with_index`), which is probably the heaviest step per row.

If the page feels slow, I'd start with 2 (run each query once and group in Ruby, halving the scans) and then 4. I can do either if you want.
</details>

