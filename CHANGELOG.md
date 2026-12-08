# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

## [0.17.0] - 2026-12-08

### Changed
- A migration drops the `keystone_ui_pages_versions` table once every page version in it is in lineage's versions table, and stops with an error, keeping the table, if any is not.

## [0.16.1] - 2026-12-08

### Fixed
- A live page or the page builder draws a bar chart whose bar has a value below zero at zero, the same way its PDF does, instead of raising the error keystone_ui 0.118 gives for a value below zero.
- A catalog element takes an optional `prepare:` step that adjusts its values before its component draws them.

## [0.16.0] - 2026-12-08

### Changed
- A page's versions are kept in the shared lineage gem's versions table instead of Keystone UI Pages' own, and a migration moves every existing version there with its number, status and contents and points each PDF at its moved version.
- Keystone UI Pages requires Ruby 3.3 or newer, since lineage's public_code dependency does.
- Keystone UI Pages now depends on lineage, so a host app copies lineage's migrations with `bin/rails lineage_engine:install:migrations` before running this gem's new migration.

## [0.15.0] - 2026-11-08

### Added
- `KeystoneUi::Pages::Sequence` takes an optional `end_label:`, the label of an entry the sequence's list shows after its last page, such as a funnel's End step. The entry cannot be opened, changed or removed from the builder and is not offered as a page to copy.
- A published page's PDF is drawn in Ruby with Prawn, so a host needs no Chrome.
- A PDF uses keystone_ui's fonts, colours, sizes and spacing, and prints paragraphs, alerts, label and value lists, buttons, accordions, tables, stats, figures, badges, progress bars, bar and line charts and host elements, leaving out elements meant only for the screen.
- A PDF follows the page's sections, rows and columns as the narrow screen lays them out, and a section taller than a printed page breaks between its rows.
- A font the host's stylesheet loads with `@font-face` prints from a `.ttf` copy served beside each font file under the same name.
- An editor or host whose page PDF cannot be made is told why.

### Removed
- The Chrome printer. `KeystoneUi::Pages.pdf_drawing=` and `KeystoneUi::Pages.chrome_path=` are still accepted and have no effect.

## [0.14.0] - 2026-11-07

### Added
- Each page in a sequence's list shows a badge saying whether it is a draft, published or unpublished.
- `KeystoneUi::Pages::Sequence` takes an optional `screen_url:`, the address of the host's own screen for the sequence. When it is given, the sequence's list shows a Flow link to it.

## [0.13.0] - 2026-11-06

### Added
- The Add page form in a sequence's list has a Start from list offering Blank page or a copy of any page in the place that the current owner owns and is not archived. A copy starts with that page's document as a draft in the sequence it was added to, is handed to the place's `adds_page_method:` like a blank page, and changes apart from the page it came from.

## [0.12.0] - 2026-11-03

### Added
- `register_place` takes `removes_page_method:`, a host controller method called with a sequence's key and the page removed. A place naming one shows Remove beside each page in the sequence's list.
- Remove opens a confirmation screen at `/pages/manage/sequences/<place>/<key>/pages/<id>/remove`. Confirming archives the page, calls the method and opens the page before it, or the sequence with no page named when it had none before it. A page the host's sequence does not answer is refused.
- When the method raises, the page stays unarchived and the error goes to the host's error handling.

## [0.11.0] - 2026-11-03

### Added
- `register_place` takes `next_page_method:`, a host controller method called with the page being shown that answers the address the visitor goes to next, or nil when there is none.
- A place with a `next_page_method:` offers a Next page element with a label staff can change. A visitor sees it as a button leading to the host's answer, worked out on each visit, and sees no button when the host answers nil. A PDF never shows it.
- In such a place a form's After submitting setting also offers `next_page`, which sends the visitor to the host's answer once the handler has received the submission, or shows the thank-you message when the host answers nil.
- `register_place` takes `publishes_sequence_method:`, a host controller method called with a sequence's key when staff press Publish in the sequence's list. A place naming one shows the Publish button, and adding a page never calls it.
- A host refuses to publish by raising `KeystoneUi::Pages::SequencePublishRefused` with the reason as its message. Staff return to the sequence screen and see the reason, or a message that the sequence is published.

## [0.10.0] - 2026-11-02

### Added
- `register_place` takes `sequence_method:`, a host controller method called with a sequence's key that answers a `KeystoneUi::Pages::Sequence` holding `title`, `pages` in order and `back_url`, or nil to refuse.
- The builder opens a sequence at `/pages/manage/sequences/<place>/<key>`, showing the sequence's title and its numbered pages beside the page being built, which is marked. Choosing a page opens it with the same list, a sequence with no pages shows an empty page area, and Back goes to the sequence's `back_url`.
- `register_place` takes `adds_page_method:`, a host controller method called with a sequence's key, the page just added and the page that was open, or nil from an empty sequence. A place with a `sequence_method:` and no `adds_page_method:` fails the app's boot.
- The sequence's list in the builder has an Add page button that opens a form for the page's name at `/pages/manage/sequences/<place>/<key>/pages/new`. The page is made in the sequence's place for the current owner with the sequence's key, handed to `adds_page_method:`, and opened on the sequence screen.
- A page keeps a `sequence_key`, set when it is made and refused if changed later. Run `bin/rails keystone_ui_pages:install:migrations` and migrate to add it.

## [0.9.0] - 2026-10-23

### Added
- A form value longer than its kind allows (text and choice 200 characters, email 254, long text 5000) is refused with an error naming the limit, and fields a form does not list are dropped before any check.
- `turnstile_site_key` and `turnstile_secret_key`: with them set, every form shows Cloudflare Turnstile and a submission Cloudflare does not confirm reaches the handler with `bot: true`. Unset, nothing is loaded from or sent to Cloudflare.
- A registered place that offers the Form element without a `submissions:` handler fails the app's boot. A handler that raises is reported through `Rails.error`, and the visitor sees the form again with their values and a message that it was not sent.
- Every form carries a hidden trap field, and a submission that fills it reaches the handler with `bot: true` while the visitor sees the normal answer.
- An editor chooses on each form whether a successful submission shows the thank-you message or sends the visitor to an address, which leaves the page even when it runs Turbo. Refusals still show their errors in place.
- A published form is hidden in print, so no PDF and no page printed from the browser shows it.
- A form field can be a choice, drawn as a menu of choices the editor lists separated by commas, or a checkbox, handed to the handler as `true` or `false`. A choice that is not one of the field's choices is refused.
- A form submission missing a required field or holding a malformed email is refused before the handler, and the visitor sees the form again in place with an error under each failed field and their values kept.
- `register_place` takes `leaves_out:`, the catalog elements that place does not offer. The builder's element list, adding an element and moving a page to the place all respect it, and a key no catalog element has fails the app's boot.
- `register_place` takes a `submissions:` handler, and a published form's submission is handed to it as a `KeystoneUi::Pages::Submission` holding the page, the version, the form's name, its element id, the values its version lists and the request. The visitor sees the form's thank-you message in place of the form. The gem stores nothing.
- A Form element: an editor names the form, lists its fields (label, field name, text, email or long text, and whether it is required) and sets its submit label and thank-you message. A published form posts to an address naming its version and form, and each visitor's form carries its own forgery token while the cached drawing holds none.
- `register_place` takes an `events:` handler, and `POST /pages/:slug/events` hands each view of that place's live pages to it as a `KeystoneUi::Pages::Event`. The gem stores nothing.
- `keystone_ui_page` sends a view from the browser when it draws the live version of a page whose place has an `events:` handler. The host layout must call `yield :head`.
- A page opened at its public address sends a view from the browser when its place has an `events:` handler. View live and PDFs send nothing.
- A click on a link or button in a reporting page is handed to the place's `events:` handler with the id of the element it sits in. Each element on a live drawing carries its id, and drawings cached before this release are drawn again.
- Reporting pages fire `keystone-ui-pages:view` and `keystone-ui-pages:click` on `document`, so a third-party analytics tag in the host layout can send them on.
- An `events:` handler that raises is reported through `Rails.error` with the page and the event's kind, and the browser gets the same answer as when it succeeds. A failed report request in the browser shows the visitor nothing.
- The event address refuses an event of an unknown kind and a click whose element is missing or not on the live version. A prerendered page sends its view only when the visitor opens it.

### Changed
- When the host has registered places, a page must belong to one of them; a page with no place is refused. A host with no places is unchanged.

### Added
- The engine has `bin/rails`, so its migrations are made with `bin/rails g migration`.

### Fixed
- A page in a place registered with `slug: false` is no longer served at the public page address, even when the host sets no view check.

## [0.8.0] - 2026-10-22

### Added
- `KeystoneUi::Pages.register_place(key, label:, default_name:, slug:)` adds one place with its own label, the word its unnamed pages start with, and whether its pages have a URL slug, so several parts of a host app can each register their own.
- The New page form shows the name an unnamed page will get as the Name field's placeholder.

### Changed
- The New page form shows the URL slug field unless the place was registered with `slug: false`, rather than hiding it whenever the link names a place.
- The slug field is labelled URL slug on the New page form and page settings.

### Removed
- `KeystoneUi::Pages.default_names`, replaced by `default_name:` on `register_place`.

## [0.7.0] - 2026-10-21

### Added
- The New page form takes a `place` in its link, creates the page in that place, and then asks for a name only.
- A page created with no name is named with its place's word from `KeystoneUi::Pages.default_names` and the next number in that place, such as "Report template 3", or "Page 3" when the place has no word.
- A page created with no slug gets a random one.
- The page list takes a `place` in its link and shows only that place's pages, and its Create and archived links keep the place.

### Changed
- Creating a page with a place the host does not name shows the New page form again instead of raising.
- The builder's Back link and the redirects after saving settings, archiving and restoring go to the page's place list when the page has a place.

## [0.6.0] - 2026-10-21

### Added
- `KeystoneUi::Pages.pdf(page, version:)` and `prepare_pdf(page, version:)` print the published version with that number, live or superseded, so a record made from an older version prints the way it draws.

## [0.5.0] - 2026-10-21

### Added
- `keystone_ui_page(page, version:)` draws the published version with that number, live or superseded, so a record made from an older version keeps drawing the way it did.

## [0.4.1] - 2026-10-20

### Fixed
- A page holding an element the catalog no longer offers draws its other elements instead of failing, marks the missing one in the editor, and reports the page through Rails' error reporter.

## [0.4.0] - 2026-10-20

### Added
- An editor gives a page a title for the browser tab, which reaches visitors when the page is published, and a host reads it from the live version.
- An editor writes a paragraph as rich text and links selected words, and visitors see only its paragraphs, line breaks and links with safe addresses, with links to other sites opening in a new tab.
- An editor types each feature's icon in a feature grid, such as an emoji, and a typed icon is drawn as text so a script in it never runs.
- An editor sets a section's background to shaded, filling the page's width in keystone_ui's muted fill colour, and its width to one of keystone_ui's page widths, with padding from keystone_ui's spacing value.

## [0.3.0] - 2026-10-19

### Added
- An editor changes a page's name, slug and place on the page's settings page, opened from the page list, and a slug another page of the same owner already uses is refused with a message.

## [0.2.0] - 2026-10-19

### Fixed
- The page list offers Create, so an editor can make a page without knowing the New page form's address.

### Added
- A page records the place it belongs to, from the places a host app names with `KeystoneUi::Pages.places`, chosen when the page is created.
- An editor sets or clears a page's access exception in the builder, from the exceptions a host app names with `KeystoneUi::Pages.access_exceptions`.
- The host app's view check reads a page's place and access exception, and the page list shows both.
- An editor unpublishes a page from the builder, and archives or restores a page from the page list, which shows each page as Draft, Published, Unpublished or Archived.
- A published page at the engine's own address is drawn with the values a host app gives for the current visitor, through the controller method it names with `KeystoneUi::Pages.values_method`, so show-when conditions and bound text work there.

## [0.1.1] - 2026-10-16

### Fixed
- A host app that loads Action View while it starts, such as one with an initializer that names `ActionView::Base`, now boots with the engine installed.

## [0.1.0] - 2026-10-16

### Added
- A drag-and-drop page builder whose pages are drawn with keystone_ui components, laid out in sections, rows and columns that move, duplicate and remove from a toolbar or the keyboard.
- An element catalog of keystone_ui components, including headings, label and value lists, tables with groups, subtotals and a total row, bar and line charts, and stats with a note, a plain style and a fallback, which a host app can add to or leave elements out of.
- Text settings that take a value the host app supplies when a page is drawn, sample values to preview them in the builder, and show-when conditions that hide a section, row or element unless a value matches.
- Phone, tablet, desktop and print widths in the builder, and Mode and Look choices that follow the host app's keystone themes.
- Published versions at `/pages/:slug`, a history of versions that can be restored, and `keystone_ui_page(page, values:)` to draw a published page inside the host app's own screens.
- Print styles and PDFs printed by Chrome or Chromium on the server, kept with Active Storage, made at publish for a page that uses no host values and on request with `KeystoneUi::Pages.pdf` or ahead of time with `prepare_pdf`.
- A list of every page with links to edit it, view it live with the chosen sample values and download its PDF.
- A Back link in the builder that returns to the address a host app names with `return_to`.
- Undo and Redo in the builder, kept with the page so they survive a reload and a publish.
- the_local notes that teach a host app's coding agents to install and use pages.
