=== CloudScale Site Analytics ===
Contributors: cloudscale, andrewjbaker
Tags: page views, analytics, statistics, view counter, cdn analytics
Requires at least: 6.2
Tested up to: 7.1
Requires PHP: 7.4
Stable tag: 2.9.525
License: GPL-2.0-or-later
License URI: https://www.gnu.org/licenses/gpl-2.0.html

Accurate page view tracking for WordPress sites behind Cloudflare and other CDNs. Counts every view even when HTML is served from cache.

== Description ==

CloudScale Site Analytics solves the fundamental problem with page view tracking on cached WordPress sites. When Cloudflare, Fastly, or any CDN serves a cached HTML page, WordPress never executes. Server side counters like Jetpack Stats miss the view entirely, resulting in severe undercounting, typically 5 to 10 times lower than actual traffic.

CloudScale uses a lightweight JavaScript beacon that fires after the cached page loads, recording every view through a REST API endpoint that bypasses the CDN cache. The result is accurate view counts regardless of cache status.

= Key Features =

* Accurate counting behind Cloudflare and other CDNs
* Session based deduplication (no double counting on refresh)
* IP throttle protection against view inflation attacks
* Dashboard widget with hourly, daily, monthly, and 6 month charts
* Top Posts and Recent Posts sidebar widgets with pagination
* Configurable view counter badge on posts (badge, pill, or minimal style)
* Five colour options for the view counter (blue, pink, red, purple, grey)
* Admin column showing views on the Posts list
* Full statistics page with period comparison and top posts
* REST API endpoints for custom integrations
* Privacy focused: IP addresses are hashed with wp_salt, never stored raw
* Optional setting (off by default) to turn off the WordPress emoji script, so emoji are drawn by the browser instead of images from the WordPress.org emoji CDN

= How It Works =

1. Cloudflare serves the cached HTML page at full speed
2. The browser loads the page and executes the beacon script
3. The beacon fires a lightweight POST to a WordPress REST endpoint
4. That endpoint bypasses CDN caching via headers and Cloudflare Cache Rules
5. WordPress records the view in the database and increments the counter
6. The page counter updates live without a reload

= Requirements =

* WordPress 6.2 or higher
* PHP 7.4 or higher
* A Cloudflare account with Cache Rules (free tier is sufficient)

== Installation ==

1. Upload the `cloudscale-site-analytics` folder to `/wp-content/plugins/`
2. Activate the plugin in Plugins > Installed Plugins
3. The database table is created automatically on activation
4. Add the Cloudflare Cache Rule (see FAQ)
5. Configure display settings in Tools > CloudScale Site Analytics > Display tab

== Frequently Asked Questions ==

= What Cloudflare Cache Rule do I need? =

In the Cloudflare dashboard go to Caching > Cache Rules > Create Rule:

* Field: URI Path
* Operator: contains
* Value: /wp-json/cloudscale-site-analytics/
* Action: Cache Status: Bypass

The plugin also sends no cache headers on every REST response, but the Cache Rule is the primary protection.

= Does it work without Cloudflare? =

Yes. The beacon approach works on any WordPress site. The Cloudflare Cache Rule is only needed if you use Cloudflare caching. Without Cloudflare, the REST endpoint is already accessible and the plugin works out of the box.

= Does refreshing the page count as another view? =

No. The beacon uses sessionStorage to deduplicate views. Each browser session records only one view per post. A new tab or new session counts as a new view.

= How is visitor privacy protected? =

IP addresses are hashed using SHA256 combined with your site wp_salt before storage. Raw IP addresses are never written to the database. The IP hash is used only for throttle protection.

== Changelog ==

= 2.9.525 =
* Fix: the 28-day traffic comparison showed "Insufficient Data" even with months of history. It now compares the last 28 days with the 28 before.

= 2.9.524 =
* Security: the REST exemption covers only the public tracking routes, and never WordPress's own check of a signed-in user's nonce.
* Maintenance: a daily job keeps referrers and sessions for 400 days and the newest 5,000 missing-page entries from the past 90 days, so anonymous traffic cannot grow these tables without limit. View history and the All Time figures are untouched.

= 2.9.523 =
* Security: referrer links in the dashboard widget and Referrers list open only for http and https addresses.
* Security: referrers shown on a post's map are escaped, so a visitor can no longer plant script that runs when an administrator opens it.
* Security: the analytics REST exemption applies only to this plugin's own routes, so it can no longer switch off another plugin's REST API lockdown.
* Security: visits with no usable address are throttled together instead of not at all, and search leaves out password-protected posts and reads at most 8 words.

= 2.9.520 =
* Changed: the Dashboard widget keeps its 30-day Smart Summary and its 1 Month and 6 Months charts for 10 minutes instead of recounting them on every visit, so the WordPress Dashboard loads faster. The 12 hour, 24 hour and today figures stay live.

= 2.9.519 =
* Fixed: country flags are built without mb_chr(), which WordPress 7.1 polyfills, so the plugin keeps working from WordPress 6.2.

= 2.9.516 =
* Changed: database tables renamed to the plugin's cspv_analytics_ prefix; existing data is moved automatically on first load.
* Changed: requires WordPress 6.2 (SQL identifiers are passed to prepare() as %i placeholders).
* Changed: turning off the WordPress emoji script is now an opt-in setting on the Display tab, off by default.
* Added: Telegram Alerts card on the IP Throttle tab, so alert credentials can be entered in this plugin.
* Security: REST beacon routes do their nonce and rate-limit checks in permission_callback; display settings save verifies its nonce.

= 2.9.515 =
* Changed: alert settings (Telegram, environment label, mute) are stored under this plugin's own prefix, migrated automatically, and kept in sync with the other CloudScale plugins.

= 2.9.490 =
* Add: Audio narration engagement tracking (play/complete events from the site's audio-narration player), reported per post in the Insights table
* Add: Insights tab 24-hour filter, plus live search on the Post Analytics and Geo Post View panels
* Add: Telegram alerts now include the site's local time (with a real timezone abbreviation, or a numeric offset when no named zone is set) and host/IP attribution
* Add: `cloudscale_alerts_muted` switch so a DR/QA copy of the site can be silenced without disarming the real site's Telegram token
* Fix: A draft preview's beacon request, which the endpoint deliberately 404s, was reported as a Telegram CRITICAL even though the workflow was working correctly; previews, private posts, and future-dated posts no longer enqueue the beacon
* Fix: Emoji resource-hint filter matched the CDN host as a substring, over-matching real WordPress hosts like ps.w.org; now compares the parsed host exactly
* Fix: Site Health panel was 30% taller than it needed to be at 10px type; metrics now sit side by side with larger type and a shared RAG-badge renderer
* Fix: All ten Insights Playwright specs were failing because the tab's JS assets were only enqueued for one of the two hook suffixes WordPress can register the page under; now enqueued under both
* Fix: WP_Error durations (e.g. a 120-second timeout) were shown to site owners in raw milliseconds; now rendered in seconds
* Fix: Alert rate limiting consolidated into one cap in the Telegram sender (dedupes repeats, caps at 6/hour and 24/day), replacing a per-call-site throttle that lost its state on every cache flush
* Fix: Dashboard widget's Top Pages list now shows 4 rows to match Top Referrers' taller header
* Fix: Views-by-country chart labels now show flag + 2-letter code with a wider axis; countries-over-time legend centered and spread out
* Fix: First WordPress.org submission review found 14 findings, all theme-supplied widget markup that cannot be escaped without breaking page structure; now allowlisted correctly instead of flagged
* Fix: DB-IP auto-update description corrected, the cron event fires daily and enforces the monthly download cadence inside its callback, not "once per month" as previously worded

= 2.9.421 =
* Fix: search-result thumbnails were forced to 150x150 on every search page even when the active theme requested a larger size; now only applied when no explicit size was requested
* Fix: shared Telegram settings card used a non-literal text domain and unescaped output, both flagged by WP.org's automated plugin checker
* Perf: Dashboard widget's Smart Summary ran the same SHOW TABLES check up to 9 times and the same top-referrers query twice per page load, both memoized per-request, no behaviour change
* Fix: Debug button and view counter no longer leak into post excerpts on listing pages, only the actual post being viewed
* Fix: View-count queue raised from 1,000/min to 10,000/min global + 2,000/min per-post caps, with a Telegram alert on saturation instead of silent drops
* Fix: deploy-all-sites.sh was deploying both sites to the same container due to a pi-connect.sh env var override that never took effect
* Fix: Help-doc screenshots were captured against the wrong site (help.cloudscale.consulting instead of andrewbaker.ninja), publishing a 404 page as every section's thumbnail
* WordPress.org approved release
* Admin menu inline style consolidated onto existing enqueue handle
* Help documentation screenshots regenerated
* All WP.org review findings resolved (Plugin Check, ABSPATH guards, enqueue violations)

= 2.9.209 =
* Remove Jetpack migration tab and all transition blending logic
* All Time Views now sources from beacon log (cspv_views_v2) only, not post meta
* Stat cards always show actual tracked views; post_meta fallback removed

= 2.9.94 =
* Unique visitors tracking with SHA-256 hashed IPs (never stored raw)
* Date range swap fix on Statistics page
* Geography map robustness improvements
* WordPress.org submission hardening: all assets bundled locally, inline style/script tags replaced with wp_enqueue APIs, uninstall.php added

= 2.9.12 =
* Site Health v2: complete rewrite, four time windows (1 Day, 7 Days, 28 Days, 90 Days) each with RAG indicator and prior-period comparison
* Insufficient Data gating: buckets without enough history show waiting state instead of misleading percentages
* Site Health results cached in wp_options for 1 hour

= 2.9.11 =
* Site Health panel on dashboard widget and Statistics page with red/amber/green indicators
* Traffic Growth and Hot Pages metrics across 7d, 30d, 90d windows

= 2.9.10 =
* Post History tab on Statistics page: search any post and see full diagnostics including log count, Jetpack imported count, and 90-day chart

= 2.9.9 =
* View Diagnostics debug panel on singular posts (admin only) with resync button

= 2.9.0 =
* Flattened plugin structure, all files in plugin root for reliable FTP/cPanel upgrades
* Deactivation hook cleans stale subdirectories from pre-2.9.0 installs

= 2.8.7 =
* Dedup toggle persistence fix: switched to yes/no string storage

= 2.8.5 =
* View Deduplication settings UI with configurable window (1h-48h)

= 2.8.4 =
* Dashboard widget referrers now has Sites/Pages toggle

= 2.8.3 =
* Statistics page referrers Sites/Pages toggle with clickable full URLs

= 2.8.2 =
* Dashboard widget shows top 3 pages and top 3 referrers in side-by-side columns

= 2.8.1 =
* Referrer tracking fixed: REST API now captures document.referrer from beacon body

= 2.8.0 =
* Client-side dedup switched to localStorage with 24h TTL
* Server-side dedup: IP hash + post ID within configurable window

= 2.7.0 =
* Fixed trending count exceeding lifetime total display bug

= 2.6.9 =
* Both widgets now have configurable date/view count colours with colour picker

= 2.6.2 =
* Fail2Ban second-tier protection: permanently blocks IPs exceeding configurable page limit

= 2.5.4 =
* Stats page shows all recorded data regardless of tracking filter
* REST endpoint enforces post type tracking filter
* Badge colour options: blue, pink, red, purple, grey
* Two layer view deduplication: client side (localStorage, 24h TTL) and server side (IP + post, 24h window)
* View counter positioned above post title
* Display settings moved into main Tools page as Display tab
* Database auto upgrade for missing columns
* Admin bypass for IP throttle during testing
* Two column grid layout for Top Posts widget on desktop
* Dashboard widget colours changed from pink to green
* Transition period logic for Jetpack migration blending
* Jetpack Stats one click migration tool

= 2.4.0 =
* All Time banner on Statistics page with lifetime totals
* All Time Top Posts panel

= 2.3.0 =
* Tracking filter: configurable post type filter for beacon recording
* Recent Posts widget (CloudScale: Recent Posts)

= 2.2.0 =
* Auto-display of view counter on single posts with no theme editing required
* Display settings: position, post type, icon, suffix, style

= 2.1.0 =
* Top Posts sidebar widget (CloudScale: Top Posts) with pagination and thumbnail support

= 1.1.0 =
* Live Statistics dashboard under Tools > Page Views
* SHA-256 + wp_salt IP hashing for privacy
* Cache-bypass headers on REST endpoint

= 1.0.0 =
* Initial release: JavaScript beacon, post meta view counter, REST endpoint, admin column

== External services ==

This plugin optionally connects to the following external services:

= Telegram Bot API (optional, alert notifications only) =
When Telegram alerts are configured, the plugin communicates with the Telegram Bot API (api.telegram.org):
* Service documentation: https://core.telegram.org/bots
* Credentials used: the bot token and chat ID entered in Tools > CloudScale Site Analytics > IP Throttle tab > Telegram Alerts. If another CloudScale plugin on the same site already has Telegram configured, this plugin reuses that bot token and chat ID (and a save here is offered to those plugins), so one configuration serves the whole suite. Nothing is sent while no bot token and chat ID are configured.
* What is sent and when: (1) When an admin clicks "Fetch Chat ID", the bot token is sent to the getUpdates endpoint to discover the chat ID. (2) When an admin clicks "Send Test", or when a plugin event needs attention (the view-recording queue backing up, or the scheduled DB-IP database update failing), the plugin calls sendMessage with the bot token, the chat ID and the alert. Each alert contains the plugin-generated alert text, the site's domain, the server's hostname and IP address, the IP address of the client whose request triggered the alert (which can be a site visitor when the alert is raised while recording a page view), the logged-in user's username if any, and the HTTP method and request URL of that request. No page view analytics or site content is transmitted.
* Telegram Privacy Policy: https://telegram.org/privacy
* Telegram Terms of Service: https://telegram.org/tos

= DB-IP Lite (optional, geolocation only) =
IP geolocation is optional. To enable it you click "Download DB-IP Lite" on the plugin's statistics page, which fetches the free DB-IP City Lite database directly from DB-IP's servers:
* Service URL: https://db-ip.com/db/ (the database file is downloaded from download.db-ip.com)
* The first download happens only when you explicitly trigger it from the admin panel. After that, while the auto-update option is enabled (it can be turned off on the statistics page), a daily WP-Cron event checks the calendar month and downloads a fresh database once per month to keep geolocation accurate. No automatic download ever occurs until you have performed the first download yourself.
* What is sent: only the standard HTTP GET request required to fetch the database file. No site, post, or visitor data is transmitted to DB-IP.
* DB-IP Privacy Policy: https://db-ip.com/privacy.php
* DB-IP Terms of Use: https://db-ip.com/tos.php
* The database file is stored locally in your site's uploads directory after download.

= OpenStreetMap (optional, geography map tiles only) =
When the optional DB-IP geolocation feature is enabled and you view the Statistics page, the geography heat-map (powered by Leaflet.js) loads map tile images from OpenStreetMap:
* Service URL: https://tile.openstreetmap.org/
* When it fires: only when an admin user views the Geography section of the Statistics page and a DB-IP database has been downloaded. Never fires on the public-facing site.
* What is sent: standard tile requests (HTTP GET for map image tiles). The request URL includes zoom level and tile coordinates; no site data, post data, or visitor data is transmitted.
* OpenStreetMap Copyright and Licence: https://www.openstreetmap.org/copyright
* Tile Usage Policy: https://operations.osmfoundation.org/policies/tiles/

= CloudScale help pages (links only) =
The admin screens contain links to the plugin's documentation on help.cloudscale.consulting and to the author's site cloudscale.consulting. These are ordinary links that open only when an admin clicks them. The plugin never sends any request or data to either host by itself.

No visitor or site data is transmitted to any external service during page view tracking. The JavaScript beacon communicates only with your own site's REST API endpoint, and view counts never leave your server.

== Third-party libraries ==

The following open-source libraries are bundled with this plugin. The minified production builds are shipped; the full, unminified source for each is available at the linked upstream project, and each is under a GPL-compatible licence:

* Chart.js 4.4.1, MIT License, https://github.com/chartjs/Chart.js/releases/tag/v4.4.1
* Leaflet 1.9.4, BSD-2-Clause License, https://github.com/Leaflet/Leaflet/releases/tag/v1.9.4
* MaxMind DB Reader (PHP), Apache License 2.0, https://github.com/maxmind/MaxMind-DB-Reader-php

== License ==

This plugin is free software released under the GPLv2 or later license.

Copyright (C) 2026 CloudScale (https://cloudscale.consulting)

You may copy, distribute and modify the software as long as you track changes/dates in source files. Any modifications to or software including (via compiler) GPL licensed code must also be made available under the GPL along with build and install instructions.

Full license text is included in LICENSE.txt and available at https://www.gnu.org/licenses/gpl-2.0.html
