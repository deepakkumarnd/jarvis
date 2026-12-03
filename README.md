# Jarvis

_Personal assistant for Deepak._

A private, single-user web app for everyday personal information: bookmarks, notes, todos, encrypted
documents and credentials, plus a live view of the machine it runs on.

The name shown in the app (header, browser tab, favicon letter and login page) and the tagline come
from the settings record and can be changed in Settings. **Jarvis** is the fallback, used before you
sign in, before the account is set up, and while settings load.

## Features

| Area | What you can do |
|---|---|
| [Sign-in](#sign-in-and-security) | Single-user username/password login; sessions last a month; everything else is behind it |
| [Dashboard](#dashboard-and-system-health) | Quick links to every app and live system health: CPU, memory, disk, network, process; devices on your network |
| [Bookmarks](#bookmarks) | Save named links; list, search, edit and delete |
| [Notes](#notes) | Markdown notes with a formatting toolbar, live preview and rich rendering |
| [Todos](#todos) | Tasks with due dates, filters, inline editing and undo |
| [Documents](#documents) | Encrypted file store: drag-and-drop uploads, previews and downloads |
| [Credentials](#credentials) | Encrypted passwords, API keys and secret notes with view/copy on demand |
| [Settings](#settings) | Brand name and tagline, account details and log out |

### Sign-in and security

- One account, created from the terminal (see [Create your account](#create-your-account)) so nobody
  can claim it through the website.
- Sessions last **one month** from sign-in, in an httpOnly, SameSite=Lax cookie (Secure over HTTPS).
  Only a SHA-256 digest of each session token is stored.
- Every page and API endpoint requires sign-in, except the bare `/up` health status.
- Sign-in is rate limited (10 attempts per 3 minutes per IP); requests that change data are rejected
  if they come from another site.
- Opening any page while signed out takes you to the login page and back afterwards. If a session
  expires mid-use, cached data is cleared and you're returned to the login page.
- Log out from Settings.

### Dashboard and system health

- Cards linking to each app; the Todos card shows how many are open.
- **System health**, refreshed every 5 seconds:
  - Headline tiles with meters for CPU usage, memory, disk and load average. Meters turn amber with a
    "High" label at 70% and red with "Critical" at 90%.
  - CPU model, physical/logical cores, clock speed, load averages and per-core usage.
  - Memory and swap: total, used, available, free, cached and buffers.
  - Storage: filesystem usage plus per-disk read/write throughput and totals.
  - Network: each interface's state, addresses, MAC, speed, live receive/send rates, totals and errors.
    Virtual interfaces (Docker bridges, veth) are hidden behind a toggle.
  - Host (OS, kernel, architecture, uptime) and the Rails process (memory, threads, uptime, database
    latency).
- **Network devices**, rescanned every minute or on demand with **Scan now**:
  - The header shows the Wi-Fi network (SSID) the server is connected to, read from NetworkManager,
    or the interface name on a wired network.
  - Every device on the server's Wi-Fi/Ethernet network, with hostname, IP address, MAC address and
    vendor. The router and this server are labelled, and so are private (randomised) MACs, which
    phones use.
  - Found without root: Jarvis sends one empty UDP packet to each address on the subnet, so the
    kernel ARPs for it, then reads the neighbour table. Docker bridges and VPNs are skipped, as are
    subnets larger than /22. Devices that are asleep may not show until they wake.
  - Hostnames come from the router's DNS, then multicast DNS (Apple devices, many Android and
    smart-home devices, Linux with Avahi). For vendor names, install the IEEE list:
    `sudo apt install ieee-data`.

### Bookmarks

- Save a link with a name; only http(s) URLs are accepted.
- Table view, newest first, 50 per page; links open in a new tab.
- Search by name as you type. The search and page are kept in the URL.
- Add and edit in a dialog; delete with confirmation.

### Notes

- Notes have a title and a **Markdown** body.
- List view shows a card grid with a large rendered preview of each note, 50 per page, most recently
  edited first.
- Editor with **Write / Preview** tabs and a toolbar for headings, bold, italic, strikethrough, code,
  links, quotes, and bulleted, numbered and task lists.
- Keyboard shortcuts: Ctrl/⌘ + B, I, E or K to format; Ctrl/⌘ + S to save.
- Renders GitHub-flavoured Markdown: tables, task lists, strikethrough and autolinks. Raw HTML isn't
  rendered and unsafe links are stripped.

### Todos

- Add a todo with an optional due date; tick it off with the checkbox or by clicking its text.
- **All / Active / Completed** tabs with live counts.
- Ordered with open todos first, soonest due date first, then undated.
- Due date badges: _Today_, _Tomorrow_, and _Overdue_ in red for open todos past their date.
- Edit inline (Enter saves, Esc cancels). Deleting shows an **Undo** button for 6 seconds.
- **Clear completed** removes every finished todo after confirmation; 50 per page.

### Documents

- A document has a name and one or more related files. Upload by **drag and drop** or by browsing,
  with a progress bar.
- Up to **100 MB per file** and 20 files per upload.
- The list shows each document's files, total size and file types; search matches document names and
  file names; 50 per page.
- The detail page lists every file with its type and size, a **Download** link and, for PDFs, images and
  text files, a **Preview** button. You can also add more files, delete files, rename the document, or
  delete it.
- Previews open in a dialog: images inline, PDFs in the browser's viewer, and text showing the first
  200 KB. HTML and SVG files are shown safely, so scripts inside them never run.
- **Encrypted at rest:** see [Data and encryption](#data-and-encryption).

### Credentials

- **Groups** (for example, one bank or service) hold named credentials of three types:
  - **Username & password**
  - **API key & secret**
  - **Secret text** (recovery codes, PINs, notes; multi-line)
- Every field is encrypted at rest. Usernames and API keys are shown on the group page; passwords,
  secret keys and secret text stay masked.
- **View** loads a secret only when you click it, and hides it again after 30 seconds or when you
  switch tabs. **Copy** copies it without revealing it on screen.
- Editing leaves a secret unchanged if its field is left blank.
- Search groups by group or credential name (never by secret value); 50 per page.

### Settings

- **Branding:** change the brand name and tagline shown in the header, browser tab, favicon and login
  page, with a live preview. Defaults: "Jarvis" / "Personal assistant for Deepak".
- **Account:** who's signed in, since when and when the session expires, plus **Log out**.

### Across the app

- Clean interface built with [shadcn/ui](https://ui.shadcn.com) and [Lucide](https://lucide.dev) icons;
  works at phone widths.
- Search terms, filters and page numbers live in the URL, so reloads and back/forward keep your place.
- Confirmation dialogs before anything is permanently deleted, and short notices after saves.

## Tech stack

| Directory | Stack | Dev port |
|---|---|---|
| `backend/` | Rails 8 (API-only), Ruby 4.0.6, SQLite, Active Storage, RSpec | 3001 |
| `frontend/` | React 19 + Vite + TypeScript, Bun, Tailwind CSS v4, shadcn/ui, TanStack Query, React Router | 3000 |

## Getting started

### Prerequisites

- Ruby (version in `.ruby-version` / `backend/.ruby-version`)
- [Bun](https://bun.sh) (version pinned in `frontend/package.json` → `packageManager`)

### Setup

```sh
bin/setup
```

Installs gems and packages and prepares the database.

### Create your account

From the `backend/` folder:

```sh
bin/rails auth:create_user        # prompts for username and password (min 10 characters)
bin/rails auth:reset_password     # sets a new password and signs out every session
bin/rails auth:sign_out_everywhere
```

### Run

```sh
bin/dev
```

Starts both apps via `Procfile.dev` (installs `foreman` on first run). Open http://localhost:3000 and
sign in.

## Deploy on your home network (nginx + HTTPS)

Production runs on this machine as a systemd service (Puma on `127.0.0.1:8080`) behind nginx, which
serves the built frontend and terminates HTTPS. The certificate comes from a local certificate
authority made with [mkcert](https://github.com/FiloSottile/mkcert), and nginx only answers devices on
private (home) networks.

**First time**, from the repo root as your normal user (it asks for your sudo password):

```sh
deploy/setup.sh
```

It installs mkcert, creates and trusts the local CA, issues a certificate for
`<hostname>.local`, the LAN IP and `localhost`, offers to copy your development data into production,
builds and publishes the frontend to `/var/www/jarvis`, installs the `jarvis` systemd service and the
nginx site, and checks `https://…/up`. Override the names with
`SERVER_NAMES="jarvis.local 192.168.1.48 localhost" deploy/setup.sh`.

**Updates** after pulling or committing changes (no sudo):

```sh
bin/deploy
```

**Other devices** must trust the local CA once: install `$(mkcert -CAROOT)/rootCA.pem` as a trusted
root/CA certificate (the setup script prints per-platform steps). Never share `rootCA-key.pem`.
Devices reach the app at `https://<hostname>.local` via mDNS (Avahi), or by IP.

| What | Where |
|---|---|
| Service | `sudo systemctl status jarvis`, logs: `journalctl -u jarvis -f` |
| nginx site | `/etc/nginx/sites-available/jarvis`, snippets in `/etc/nginx/snippets/jarvis-*.conf` |
| Certificate | `/etc/nginx/ssl/jarvis.{crt,key}` (re-run `deploy/setup.sh` to renew; mkcert certificates last about 2 years) |
| Production data | `backend/storage/production*.sqlite3` and `backend/storage/production_files/` |

Production keeps its own database and document files, separate from development's, so you can keep
developing with `bin/dev` (ports 3000/3001) without touching production. Uploads stream through nginx
without being spooled to disk, and decrypted downloads are never written to nginx's temporary files.

## Run production with Docker (macOS)

On a Mac, production runs in Docker Desktop with `compose.yaml` and starts at login through a
launchd service. One port serves both the app and the backend over HTTPS, with a
[mkcert](https://github.com/FiloSottile/mkcert) certificate, and can be opened to other devices on
your network (`JARVIS_BIND_ADDRESS`).

| | |
|---|---|
| **App** | https://jarvis.local:800 (`DOCKER_JARVIS_PORT`): nginx serves the built React app and proxies `/api` and `/up` to Rails |
| **Backend** | https://api.jarvis.local:800 (`JARVIS_API_HOST`, same port): nginx proxies everything to Rails (API, `/up`, `/metrics`) |
| **Certificate** | `certs/jarvis.{crt,key}` (`JARVIS_CERTS`, gitignored), made by `bin/cert`, mounted into the web container |
| **Data** | `~/jarvis-data`, mounted at `/rails/storage` (`production*.sqlite3` and `production_files/`) |

```
                   ┌─ web container: nginx :443 (TLS ends here) ───────┐
:800 ─HTTPS→       │ api.jarvis.local  everything ─────────────┐       │
                   │ any other name    React app; /api, /up ───┤       │
                   └───────────────────────────────────────────┼───────┘
                                                 plain HTTP (Docker network)
                                                               ↓
                   api container: Thruster :444 → Puma 127.0.0.1:3000 (1 process, 3 threads) → Rails
                                                               └─ Solid Queue (jobs) runs inside Puma
```

Only the web container publishes a port, and Puma listens only inside the api container
(`BINDING=127.0.0.1`), so Rails is reachable only through nginx and Thruster. On this Mac,
`/etc/hosts` must map `jarvis.local` and `api.jarvis.local` to `127.0.0.1` (other devices can't look
these names up; they use the Mac's `.local` name or IP, which reach the app):

```sh
sudo sh -c 'printf "127.0.0.1\tapi.jarvis.local\n::1\tapi.jarvis.local\n" >> /etc/hosts'
```

`backend/config/master.key` is mounted read-only to unlock the encryption keys; there's no separate
production credentials file, so don't create one (see [Data and encryption](#data-and-encryption)).
Sign in on port 800: the session cookie belongs to the address it was set on. Plain-HTTP requests
are redirected to `https://`.

> `bin/compose` runs the `docker` on your `PATH`, so a shell alias such as `docker` → `sudo docker`
> doesn't affect it. To use another CLI, set `DOCKER`, e.g. `DOCKER=~/.docker/bin/docker bin/compose ps`.

### First time

1. Put the production data in `~/jarvis-data`, or set `JARVIS_DATA` to another folder. An empty
   folder works too: the database is created on first start, then create your account with
   `bin/compose exec api bin/rails auth:create_user`.
2. From the repo root, create your settings file and the HTTPS certificate, then build and start:

   ```sh
   cp .env.example .env
   bin/cert                  # needs mkcert: brew install mkcert nss
   bin/compose up -d --build
   ```

   `bin/cert` trusts your mkcert certificate authority on this Mac (a no-op if it already is) and
   issues a certificate for `JARVIS_HOSTS`, `JARVIS_API_HOST` and `::1`. Re-run it after changing
   those names or to renew (about every 2 years), then `bin/compose restart web`. `bin/compose up`
   refuses to start without the certificate, and warns about names the certificate doesn't cover.

3. Open https://jarvis.local:800 and sign in.

Settings come from `.env` (gitignored):

| Variable | `.env.example` | Meaning |
|---|---|---|
| `JARVIS_PORT` | 443 | Port nginx listens on inside the web container, for both names. Thruster (Rails) listens on the next port up (444) in the api container |
| `DOCKER_JARVIS_PORT` | 800 | Published port (800 → web:443) for both the app and the backend. Set it to 443 for https://jarvis.local and https://api.jarvis.local with no port |
| `JARVIS_BIND_ADDRESS` | 127.0.0.1 | `127.0.0.1`: this Mac only. `0.0.0.0`: other devices on your network too (needs `METRICS_TOKEN`) |
| `JARVIS_HOSTS` | `jarvis.local localhost 127.0.0.1` | Names and IPs the app answers to (Rails `APP_HOSTS`) and the certificate covers |
| `JARVIS_API_HOST` | `api.jarvis.local` | Name the backend answers to; everything else gets the app. On the certificate and in Rails' `APP_HOSTS` |
| `METRICS_TOKEN` | empty | Bearer token for `/metrics`; required unless `JARVIS_BIND_ADDRESS` is `127.0.0.1` |
| `JARVIS_CERTS` | `certs/` | Folder holding `jarvis.crt` and `jarvis.key` (made by `bin/cert`) |

### Other devices on your network

1. In `.env`, set `JARVIS_BIND_ADDRESS=0.0.0.0`, set `METRICS_TOKEN` (`openssl rand -hex 32`), and
   add this Mac's Bonjour name (System Settings → General → Sharing → Local hostname, e.g.
   `my-mac.local`) and LAN IP (`ipconfig getifaddr en0`) to `JARVIS_HOSTS`.
2. Run `bin/cert`, then `bin/compose up -d`.
3. On each device, trust your CA once: install `$(mkcert -CAROOT)/rootCA.pem` as a trusted root
   certificate (`bin/cert` prints per-platform steps). Never share `rootCA-key.pem`.
4. Open `https://my-mac.local:800`, or `https://<LAN IP>:800`. Those names reach the app;
   `api.jarvis.local` resolves only on this Mac (see the `--resolve` example under
   [Metrics](#metrics-prometheus) to reach the backend from another machine).

If macOS asks whether Docker may accept incoming connections, allow it. If your router gives the
Mac a new IP, update `JARVIS_HOSTS` and re-run `bin/cert`, or use the `.local` name. Docker Desktop
hides client addresses, so Rails sees every request as coming from Docker's gateway: session IPs in
the app show that address, and the sign-in rate limit is shared by all devices.

Compose can't do arithmetic, so run it through `bin/compose`, which reads `.env`, exports the
port Rails listens on inside its container (`JARVIS_API_PORT` = `JARVIS_PORT` + 1) and passes its
arguments to `docker compose`. Plain `docker compose` refuses to start without it. After changing a
port, run `bin/compose up -d` to recreate the containers.

### Start at login (launchd)

`bin/start-service.sh` waits for Docker Desktop (opening it if needed), runs `bin/compose up -d`,
then stays in the foreground streaming the container logs, so launchd restarts everything if the
containers stop. When launchd stops the service, it stops the containers.

Install it as `~/Library/LaunchAgents/com.deepsnapster.jarvis.plist` (adjust the paths to your clone):

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.deepsnapster.jarvis</string>
    <key>ProgramArguments</key>
    <array>
        <string>/Users/you/Work/jarvis/bin/start-service.sh</string>
    </array>
    <key>WorkingDirectory</key>
    <string>/Users/you/Work/jarvis</string>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/Users/you/Work/jarvis/log/launchd.out.log</string>
    <key>StandardErrorPath</key>
    <string>/Users/you/Work/jarvis/log/launchd.err.log</string>
</dict>
</plist>
```

```sh
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.deepsnapster.jarvis.plist   # load it
launchctl kickstart -k gui/$(id -u)/com.deepsnapster.jarvis                             # restart it
launchctl bootout gui/$(id -u)/com.deepsnapster.jarvis                                  # stop and unload it
```

Turn on *Start Docker Desktop when you sign in* (Docker Desktop → Settings → General), or let the
script open it. The service starts production, not the dev server; run `bin/dev` yourself when you
need it (ports 3000/3001, so they don't clash with production's 800).

### Update after code changes

From the repo root:

```sh
bin/compose up -d --build        # both images
bin/compose up -d --build api    # backend only
bin/compose up -d --build web    # frontend only
```

This rebuilds only what changed (gems and packages are reinstalled only when their lockfiles change)
and recreates only the containers whose image changed. Pending migrations run automatically when the
api container starts (`db:prepare`), and your data in `~/jarvis-data` is never touched. The launchd
service doesn't need a restart: if its log stream ends when a container is recreated, launchd simply
reruns the script. Restarting the service alone (`launchctl kickstart -k …`) does **not** rebuild, so
it won't pick up code changes.

### Day to day

| Task | Command |
|---|---|
| Status | `bin/compose ps` (both `Up`, api `healthy`) |
| Logs | `bin/compose logs -f api` (or `web`); service log: `log/launchd.out.log` |
| Health | `curl -s https://api.jarvis.local:800/up` |
| Rails console | `bin/compose exec api bin/rails console` |
| Stop / start | `bin/compose stop` / `bin/compose up -d` |

### Back up

SQLite runs in WAL mode, so copy the data only while the app is stopped, and before updates whose
migrations change data:

```sh
bin/compose stop
cp -a ~/jarvis-data ~/jarvis-data.bak-$(date +%F)
bin/compose up -d
```

Back up `backend/config/master.key` too: without it, the data can't be decrypted.

## Data and encryption

- **Database and files** live in `backend/storage/` (SQLite plus Active Storage blobs; production uses
  `production*.sqlite3` and `production_files/`). This folder is git-ignored, so it holds the only copy
  of your data.
- **Documents:** each file is encrypted with its own random AES-256-GCM key before it's written to
  Active Storage; only ciphertext is stored. Per-file keys are encrypted in the database with Active
  Record Encryption. Files are decrypted only when downloaded or previewed, and their SHA-256 checksum
  is verified on every read. Encryption and decryption stream in 1 MB chunks, so large files never sit
  in memory, and decrypted temporary files are deleted as soon as the download is sent.
- **Credentials:** every field is encrypted with Active Record Encryption. Secrets are returned only by
  the dedicated secret endpoint (`Cache-Control: no-store`) and are filtered from the Rails logs.
- **Plaintext metadata:** document names, file names/types/sizes and credential names stay
  unencrypted so they're searchable.
- **Keys:** Active Record Encryption keys live in `backend/config/credentials.yml.enc`, which is
  unlocked by `backend/config/master.key`.

> **Back up `backend/config/master.key`** (it's git-ignored). Without it, the credentials file, and
> with it every stored document and credential, can't be decrypted.

### Moving to another computer

1. Stop the app (`sudo systemctl stop jarvis` and `bin/dev`); SQLite runs in WAL mode, so copy only
   while it's stopped.
2. Copy the code, `backend/storage/` and `backend/config/master.key` (keep the key private:
   `chmod 600`).
3. On the new machine, install Ruby, Bun and nginx, run `bin/setup`, then `deploy/setup.sh`.

## Health check

`GET /up` returns JSON: `200` when the app and database are healthy, `503` otherwise. Kamal and load
balancers only look at the status code, so it stays public.

Signed-out requests get only the status. Host metrics (CPU, memory, disk usage and I/O, network
interfaces and the Rails process) are included for a signed-in user. An external monitor can also get
them in production by sending `X-Health-Token` matching the `HEALTH_METRICS_TOKEN` environment
variable. Metrics are read from `/proc` and `/sys`, so they're Linux-only; elsewhere those sections
are `null`.

## Metrics (Prometheus)

`GET /metrics` serves metrics in the Prometheus text format. With Docker, scrape the backend:
`https://api.jarvis.local:800/metrics` (the scraper needs `rootCA.pem` to trust the certificate, and
`METRICS_TOKEN` is required when the port is open to the network). With the systemd setup, nginx
doesn't proxy it, so scrape Rails from the same machine: `http://127.0.0.1:<port>/metrics`.
Setting `METRICS_TOKEN` requires `Authorization: Bearer <token>` (Prometheus' `authorization`
scrape option); generate one with `openssl rand -hex 32`.

Check it with curl from the repo root (it reads the token from `.env`):

```sh
curl -H "Authorization: Bearer $(grep '^METRICS_TOKEN=' .env | cut -d= -f2)" https://api.jarvis.local:800/metrics
```

macOS's built-in curl trusts the mkcert CA through the system keychain. Elsewhere (another device,
or Homebrew's curl), pass the CA certificate; copy only `rootCA.pem`, never `rootCA-key.pem`.
`api.jarvis.local` only resolves on this Mac, so from another machine tell curl the Mac's address:

```sh
curl --cacert rootCA.pem --resolve api.jarvis.local:800:<mac-ip> \
     -H "Authorization: Bearer <token>" https://api.jarvis.local:800/metrics
```

Without the token the response is `401`. Avoid `-k`/`--insecure`: it skips checking that you're
talking to your server.

| Metric | What it measures |
|---|---|
| `http_server_requests_total{code, method, path}` | Requests handled, by status code, method and route |
| `http_server_request_duration_seconds{method, path}` | Request latency histogram |
| `http_server_exceptions_total{exception}` | Unhandled exceptions, by class |
| `solid_queue_jobs{state, queue}` | Background jobs that are ready, scheduled, claimed (running), failed or blocked |
| `solid_queue_oldest_ready_job_age_seconds` | How long the oldest ready job has waited for a worker |
| `solid_queue_processes{kind}` | Solid Queue processes (worker, dispatcher, scheduler, supervisor) with a recent heartbeat |

- **`path`** is the Rails route pattern (e.g. `/api/notes/:id(.:format)`), not the raw URL; requests
  that match no route share `unmatched`, so scanners can't create unbounded series.
- **Request metrics** are kept in memory in the Puma process: they reset when the app restarts
  (use `rate()`/`increase()`), and they assume one Puma process. With `WEB_CONCURRENCY` above 1,
  switch to `Prometheus::Client::DataStores::DirectFileStore` (see
  `backend/config/initializers/prometheus.rb`).
- **Queue metrics** are read from Solid Queue's database on every scrape, so they're accurate across
  processes. They're only reported where Solid Queue runs jobs (production); if the queue database
  fails, `/metrics` still serves the request metrics. Job execution time per job class isn't measured.

Example scrape config (`prometheus.yml`):

```yaml
scrape_configs:
  - job_name: jarvis
    static_configs:
      - targets: ["api.jarvis.local:800"]
    scheme: https
    tls_config: { ca_file: /path/to/rootCA.pem }   # $(mkcert -CAROOT)/rootCA.pem
    # With METRICS_TOKEN set:
    # authorization: { type: Bearer, credentials_file: /etc/prometheus/jarvis_metrics_token }
```

Example alerting rules (a rules file listed under `rule_files`):

```yaml
groups:
  - name: jarvis
    rules:
      - alert: JarvisJobsStuck
        expr: solid_queue_oldest_ready_job_age_seconds > 300
      - alert: JarvisJobWorkerDown
        expr: absent(solid_queue_processes{kind="worker"})  # a dead worker reports no series at all
      - alert: JarvisJobsFailing
        expr: sum(solid_queue_jobs{state="failed"}) > 0
```

## API

All endpoints are under `/api`, return JSON and require a session cookie, except `POST /api/session`.
Lists are paginated with `?page=` (50 per page) and return `{ data, meta }`.

| Resource | Endpoints |
|---|---|
| Session | `GET`, `POST`, `DELETE /api/session` |
| Settings | `GET`, `PATCH /api/settings` |
| Bookmarks | `/api/bookmarks` CRUD; `GET /api/bookmarks/search?q=` |
| Notes | `/api/notes` CRUD (the list returns previews; `GET /api/notes/:id` returns the full body) |
| Todos | `/api/todos` CRUD with `?status=all\|active\|completed`; `DELETE /api/todos/completed` |
| Documents | `/api/documents` (multipart upload, `?q=` search), `POST`/`DELETE /api/documents/:id/files`, `GET …/files/:id/download[?disposition=inline]` |
| Credentials | `/api/credential_groups` (`?q=` search), `/api/credential_groups/:id/credentials`, `GET …/credentials/:id/secret` |
| Health | `GET /up` (outside `/api`) |
| Metrics | `GET /metrics` (outside `/api`, Prometheus format; see [Metrics](#metrics-prometheus)) |

## Development

- Requests from the frontend to `/api/*` and `/up` are proxied by Vite to Rails, so use relative URLs
  (`fetch("/api/...")`) and put backend routes under `namespace :api` in `backend/config/routes.rb`.
- **Backend checks** (in `backend/`): `bundle exec rspec`, `bin/rubocop`, `bin/brakeman`, or all of them
  with `bin/ci`. Specs use FactoryBot and Faker, and request specs sign in automatically.
- **Frontend checks** (in `frontend/`): `bun run lint` and `bun run build` (type-checks and builds).
- **CI:** GitHub Actions runs the backend and frontend workflows when their folders change.

### Dependencies

- Backend: `bundle add <gem>` inside `backend/`; commit `Gemfile.lock`.
- Frontend: `bun add <pkg>` (or `bun add -d`) inside `frontend/`; commit `bun.lock`. Don't use npm/yarn here.
- UI components: add one with `bunx --bun shadcn@latest add <component>` inside `frontend/`
  (files land in `src/components/ui/`).
- CI installs with frozen lockfiles; Dependabot opens weekly update PRs for both.
