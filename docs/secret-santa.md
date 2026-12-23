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

## Opening the presents together

Each Secret Santa has one more link, in the admin, to open on the day with everyone in the room. They pick one of three ways to do it, and the page guides them:

- **Clues**: each person describes who they drew while the others guess. Whoever gets the present goes next.
- **Guess your Santa**: each person opens their present and guesses who gave it. Their Santa goes next.
- **All at once**: a countdown, then everyone hands over their present at the same time.

The names stay hidden until tapped, and each turn is a page of its own, so nothing shows early. Anyone with the link can see who had whom, so it's best not shared before the day. The page starts in the language most of the people have, and they can change it.

| Picking a way (Portuguese) | Who goes first (Portuguese) | A turn with clues (Portuguese) |
|---|---|---|
| <img src="screenshots/secret-santa/08-reveal-pt-ways.png" width="200" alt="Portuguese page with the three ways to open the presents"> | <img src="screenshots/secret-santa/09-reveal-pt-who-first.png" width="200" alt="Portuguese page with how clues work and a button for each person"> | <img src="screenshots/secret-santa/10-reveal-pt-clues.png" width="200" alt="Portuguese page for Ana's turn, with the present closed"> |

| After guessing (English) | The countdown (Catalan) | Who had whom (Catalan) |
|---|---|---|
| <img src="screenshots/secret-santa/11-reveal-en-guess-open.png" width="200" alt="English page showing who gave Diogo the present, and who goes next"> | <img src="screenshots/secret-santa/12-reveal-ca-countdown.png" width="200" alt="Catalan page during the countdown"> | <img src="screenshots/secret-santa/13-reveal-ca-done.png" width="200" alt="Catalan page listing who gave to whom"> |

## The admin

Making a Secret Santa:

<img src="screenshots/secret-santa/01-admin-new.png" width="800" alt="Admin form for a new Secret Santa">

After keeping two pairs apart, setting two languages and drawing the names. If someone drops out after the draw, removing them only changes the match of whoever drew them. Two people change when that handover would have someone draw themself (because the two had drawn each other) or someone they're kept apart from, so they swap with one other person. Everyone else keeps who they have.

<img src="screenshots/secret-santa/02-admin-drawn.png" width="800" alt="Admin page with people, languages, links, pairs kept apart, the draw and the link to open the presents">

## Taking them again

[`script/secret_santa_screenshots_test.rb`](../script/secret_santa_screenshots_test.rb) takes them with headless Chrome against the test database, never real data. To refresh these after design changes:

```sh
SCREENSHOT_SCALE=1 SCREENSHOT_DIR=docs/screenshots/secret-santa bin/rails test script/secret_santa_screenshots_test.rb
```

Without the two options, it saves 2x copies to `tmp/secret-santa-screenshots/`, which aren't committed.

When a pull request retakes them, add its link to their rows in [the list of screenshots](screenshots/README.md).
