# Seasonal looks

At the end of each year the site dresses up for Christmas and then for the new year, going by the date in Lisbon:

- **Christmas**, from 12 to 27 December: "Merry Christmas from Porto" along the top of every page, with a string of twinkling lights hanging under it, and snow falling over the homepage photo.
- **The new year**, from 28 December to 2 January: "Happy New Year from Porto" in gold, with confetti and sparkles under it, and confetti falling over the homepage photo.

The rest of the year the site looks as usual. `Season` picks the look, and `shared/_season.html.erb` and the "Seasons" part of `application.scss` draw it, with tiles from `app/assets/images/season`. The lights twinkle and the snow and confetti fall only when the visitor's system allows motion.

The screenshots below were taken for [#266](https://github.com/simaob/simaobelchior/pull/266), which added the seasonal looks, and [the list of screenshots](screenshots/README.md) has the pull request behind each one.

## Christmas

<img src="screenshots/seasonal-looks/01-christmas-home.png" width="800" alt="Homepage with a dark green band saying Merry Christmas from Porto, lights hanging under it and snow over the photo">

| On a phone | Other pages |
|---|---|
| <img src="screenshots/seasonal-looks/02-christmas-home-phone.png" width="200" alt="Homepage on a phone with the Christmas band, lights and snow"> | <img src="screenshots/seasonal-looks/03-christmas-blog.png" width="600" alt="Blog index with the Christmas band and lights"> |

## The new year

<img src="screenshots/seasonal-looks/04-new-year-home.png" width="800" alt="Homepage with the band saying Happy New Year from Porto in gold, confetti under it and confetti over the photo">

<img src="screenshots/seasonal-looks/05-new-year-about.png" width="800" alt="About page with the new year band and confetti">

## Taking them again

[`script/seasonal_looks_screenshots_test.rb`](../script/seasonal_looks_screenshots_test.rb) takes them with headless Chrome against the test database, with the clock moved to a day in each season. To refresh these after design changes:

```sh
SCREENSHOT_SCALE=1 SCREENSHOT_DIR=docs/screenshots/seasonal-looks bin/rails test script/seasonal_looks_screenshots_test.rb
```

Without the two options, it saves 2x copies to `tmp/seasonal-looks-screenshots/`, which aren't committed. The snow and confetti land somewhere different each time.

When a pull request retakes them, add its link to their rows in [the list of screenshots](screenshots/README.md).
