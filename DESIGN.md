# Pinecone design

The decisions and rules behind Pinecone.

## The idea

Each person runs their own small site for sharing posts and albums with
friends and family. An iOS app lets you follow everyone in one feed, and
lets site owners post and manage their site.

- **No algorithm.** Feeds show posts from people you follow, newest first.
- **No ads, no tracking, no data collection.** Photos live on the owner's
  server, not in anyone's database.
- **No central service.** Every site is independent; the app talks to each
  site directly.

## Who uses it

- **Owner:** runs a site, posts photos. Exactly one owner per site.
- **Members:** people the owner has invited. They don't need a site of their
  own to follow along, in a browser or in the app.

Design for members first: they check in now and then, often on a phone, and
shouldn't need to know anything about how the site is hosted.

## Core concepts

### Posts and albums are separate things

- **Post:** a moment. A few photos (or none) plus text. Limit: **10 photos**.
- **Album:** a collection, usually a trip or an ongoing theme. Can hold
  hundreds of photos.

### People and access

- One owner per site. The admin's **People** page lists everyone the owner
  shares the site with; the owner isn't listed (their account is in
  Settings).
- Joining is by **one invite link per site**. "Make a new link" replaces it:
  the old link stops working, people who already joined keep access.
- Removing someone signs them out everywhere and deletes their account. The
  invite link is shared, so they could rejoin with it; if that's a concern,
  make a new link. Existing members aren't affected.

### Comments and likes

- Both are **off by default** and toggled in Settings.
- One like per person per post. When a feature is off, hide it completely
  (no empty counts or disabled buttons).

### The web admin is the baseline

Everything an owner needs must work in the browser without the iOS app.

## Photos

Never crop a photo where someone is meant to look at it. Crop only where
photos are small and many, or to trim extreme shapes in a feed preview.
Which rule applies depends on what the person is doing, not which screen
they're on:

- **Looking at a photo** (a post's photos, the full-size viewer): show the
  whole photo at its real aspect ratio. Never crop. In a post, photos stack
  one per row, each filling the column's width; never paired up or shrunk to
  fit the screen height.
- **Browsing a collection on a wide screen** (an album in a browser):
  justified rows at real aspect ratios, in order.
- **Browsing a collection on a narrow screen** (an album on a phone): a
  grid of square crops; tapping opens the photo uncropped.
- **Scrolling a feed** (many posts in a row): a feed shows a preview of each
  post: its first photo, full width, plus "+N more" when there are more; the
  rest are on the post itself. The photo keeps its shape between 4:5 (tall)
  and 1.91:1 (wide); beyond that it's cropped from the center to the nearest
  limit. Same on wide and narrow screens. The whole photo links to the post.
- **Managing or picking photos** (thumbnails in lists, upload tiles, photo
  pickers): square crops.
- **Checking a photo before publishing**: the whole photo, letterboxed on a
  neutral background, so the owner sees exactly what they're posting.

In a post's own layout, landscape photos go full width and portrait photos
sit in pairs.

- **Justified rows:** go through photos in order, fill a row at a target
  height (about 250 px), scale the row to fit the width exactly, repeat.
  Don't stretch the last row. Cap extreme ratios (panoramas, screenshots).
  No masonry: it scrambles order.
- **Dimensions:** every image's width and height must be available before
  it loads (Active Storage's analyzed metadata, or copied onto
  `Attachment`), so layouts are computed up front, `<img>` tags get
  `width`/`height` (no layout shift), and the app can size cells before
  downloading. Until analysis finishes, use a square placeholder.
- **Viewer:** previous/next by arrows, keyboard and swipe; "3 of 55"; close
  with X, Esc or swipe down; each photo has its own URL; preload neighbours;
  download the original.

## Visual design

- Warm, calm, a bit editorial: paper background, deep forest green, one amber
  accent. No decorative gradients, no emoji in the UI.
- Fonts: Fraunces for headings (600), DM Sans for everything else (400,
  500, 600).

| Token | Value | Use |
|---|---|---|
| forest | `#16241E` | Text, primary buttons, admin sidebar |
| paper | `#F6F2EA` | Page background |
| card | `#FBFAF6` | Cards, headers, app background |
| paper-2 | `#EFE8DA` | Segmented controls, quiet fills |
| border | `#E2DACB` | Card borders, dividers |
| input-border | `#857C6E` | Input borders, dashed upload tiles (3:1 or more on every page and card background) |
| ink-soft | `#4A5048` | Secondary text |
| amber | `#E8A23A` | Badges, selection (dark text on it) |
| amber-text | `#8A540B` | Links and eyebrows on any light background |
| amber-tint | `#F3E2C2` / `#FBF0DC` | Privacy pill, banners, selected option |
| like | `#C2462E` | Filled heart |
| viewer-bg | `#101814` | Photo viewer |

- Text contrast at least 4.5:1; input borders and other control edges at
  least 3:1. Touch targets at least 44 px.
- Every page works at phone width: menus stack, the admin sidebar moves
  above content, wide tables scroll sideways.
