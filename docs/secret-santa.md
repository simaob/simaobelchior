# Secret Santa

Draws for family and friends, set up in the admin. Each person gets their own link to a Christmas page that shows who they're buying for and how much to spend, in English, Portuguese or Catalan. [CLAUDE.md](../CLAUDE.md#secret-santa) says where the code is.

The people in these screenshots are invented. They were taken for [#264](https://github.com/simaob/simaobelchior/pull/264), which added Secret Santa, and [the list of screenshots](screenshots/README.md) has the pull request behind each one.

## Each person's page

The present stays closed until they tap it, so nobody looking over their shoulder sees the name.

| Before opening (Portuguese) | Opened (Portuguese) | Opened (English) | Before the draw (Catalan) |
|---|---|---|---|
| <img src="screenshots/secret-santa/03-page-pt-closed.png" width="200" alt="Portuguese page with the present closed"> | <img src="screenshots/secret-santa/04-page-pt-open.png" width="200" alt="Portuguese page with the present open and the name on a gift tag"> | <img src="screenshots/secret-santa/05-page-en-open.png" width="200" alt="English page with the present open"> | <img src="screenshots/secret-santa/06-page-ca-not-drawn.png" width="200" alt="Catalan page saying the names haven't been drawn yet"> |

On a desktop, in Catalan:

<img src="screenshots/secret-santa/07-page-ca-desktop.png" width="700" alt="Catalan page on a desktop with the present open">

## The admin

Making a Secret Santa:

<img src="screenshots/secret-santa/01-admin-new.png" width="800" alt="Admin form for a new Secret Santa">

After keeping two pairs apart, setting two languages and drawing the names. If someone drops out after the draw, removing them only changes the match of whoever drew them. Two people change when that handover would have someone draw themself (because the two had drawn each other) or someone they're kept apart from, so they swap with one other person. Everyone else keeps who they have.

<img src="screenshots/secret-santa/02-admin-drawn.png" width="800" alt="Admin page with people, languages, links, pairs kept apart and the draw">

## Taking them again

[`script/secret_santa_screenshots_test.rb`](../script/secret_santa_screenshots_test.rb) takes them with headless Chrome against the test database, never real data. To refresh these after design changes:

```sh
SCREENSHOT_SCALE=1 SCREENSHOT_DIR=docs/screenshots/secret-santa bin/rails test script/secret_santa_screenshots_test.rb
```

Without the two options, it saves 2x copies to `tmp/secret-santa-screenshots/`, which aren't committed.

When a pull request retakes them, add its link to their rows in [the list of screenshots](screenshots/README.md).
