# CLAUDE.md

Pinecone: a self-hosted site for sharing posts and albums privately with
friends and family. Each person runs their own instance. See `DESIGN.md` for the
product and design decisions. Read it before changing anything user-facing.

## Stack

- Rails 8.1, Ruby (see `.ruby-version`), SQLite
- Hotwire (Turbo, Stimulus) with importmap. No Node build step.
- Propshaft for assets; Active Storage with `image_processing` / libvips for images
- Solid Queue, Solid Cache, Solid Cable
- Served by Thruster (automatic Let's Encrypt via `TLS_DOMAIN`)
- Shipped as a Docker image on GHCR; `install.sh` installs **and updates** a
  server, so it must stay safe to re-run

## Commands

- `bin/setup`: install dependencies, prepare the database
- `bin/dev`: run locally
- `bin/rails test` and `bin/rails test:system`: tests (Minitest)
- `bin/rubocop`: style
- `bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit`: security checks
- `bin/ci`: runs every check in `config/ci.rb`: all the checks in the GitHub workflow,
  plus setup and a seeds check. Run it before calling work done.

## Domain model

- `Account`: the single site. Holds settings (`enable_comments`,
  `enable_reactions`) and the `join_code` used by the invite link
  (`/join/:join_code`); `reset_join_code` makes a new one.
- `User`: everyone on the site. `admin: true` is the owner. Design assumes
  exactly one owner per site.
- `Post`: `message` plus ordered `attachments`; has `reactions` (likes, one
  per user) and `comments`.
- `Attachment`: one photo on a post (`has_one_attached :file`, `position`).

## Rules

- **Self-hosters run updates.** Every migration runs on servers you
  don't control, with real photos on them. Migrations must be additive and
  safe on existing data; never drop or rewrite data without a migration path.
  Don't break `install.sh` or the container's env vars and volume layout.
- **Privacy is the product.** No analytics, tracking, third-party scripts or
  external calls from the app.
- **Never crop photos where people look at them.** Follow the photo layout
  rules in `DESIGN.md`.
- Prefer the Rails way: RESTful controllers, server-rendered views, Turbo for
  interactivity, small Stimulus controllers. Add gems only when clearly worth it.
- Work screen by screen. Write or update tests with each change.
