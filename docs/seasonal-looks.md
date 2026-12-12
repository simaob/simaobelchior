# Seasonal looks

At the end of each year the site dresses up for Christmas and then for the new year, going by the date in Lisbon:

- **Christmas**, from 12 to 27 December: a small tree after the name in the header, with a star that twinkles and baubles that blink. Pale snowflakes drift down behind the header and the headings, fading out before the text below them, and snow falls over the homepage photo.
- **The new year**, from 28 December to 2 January: two small fireworks after the name, bursting in turn, with confetti falling behind the headings and over the homepage photo.

The rest of the year the site looks as usual. `Season` picks the look. `shared/_season_mark.html.erb` draws the tree and the fireworks, the layout adds the layer the snow and confetti fall in, and the "Seasons" part of `application.scss` moves them, with tiles from `app/assets/images/season`. Nothing moves when the visitor's system asks for less motion.

The screenshots below were taken for [#266](https://github.com/simaob/simaobelchior/pull/266), which added the seasonal looks, and [the list of screenshots](screenshots/README.md) has the pull request behind each one. They pause the animations at the same moment each time.

## Christmas

<img src="screenshots/seasonal-looks/01-christmas-home.png" width="800" alt="Homepage with a small tree after the name, pale snowflakes behind the heading and snow over the photo">

| On a phone | An article |
|---|---|
| <img src="screenshots/seasonal-looks/02-christmas-home-phone.png" width="200" alt="Homepage on a phone with the tree after the name and snow"> | <img src="screenshots/seasonal-looks/03-christmas-article.png" width="600" alt="Article page with the tree after the name and snowflakes behind the title"> |

## The new year

<img src="screenshots/seasonal-looks/04-new-year-home.png" width="800" alt="Homepage with two fireworks after the name and confetti behind the heading and over the photo">

<img src="screenshots/seasonal-looks/05-new-year-blog.png" width="800" alt="Blog index with fireworks after the name and confetti behind the heading">

## Taking them again

[`script/seasonal_looks_screenshots_test.rb`](../script/seasonal_looks_screenshots_test.rb) takes them with headless Chrome against the test database, with the clock moved to a day in each season. To refresh these after design changes:

```sh
SCREENSHOT_SCALE=1 SCREENSHOT_DIR=docs/screenshots/seasonal-looks bin/rails test script/seasonal_looks_screenshots_test.rb
```

Without the two options, it saves 2x copies to `tmp/seasonal-looks-screenshots/`, which aren't committed.

When a pull request retakes them, add its link to their rows in [the list of screenshots](screenshots/README.md).
