# Smart Park

Smart Park is a student project MVP for parking discovery, reservations, and resident discount review. This revision adds PostgreSQL/PostGIS persistence, account registration and login, signed HTTP-only sessions, admin-only resident review, and transactional reservation inventory updates.

The interface is separated into Home, Find Parking, Reservations, Resident Discount, Admin Review, and Project Information pages. It includes a persisted light/dark theme toggle, navigation dropdown, parking-type/radius filters, browser geolocation search, booking estimates, cancellation, resident-request status, and an optional browser reminder while the reservations page remains open.

## Run locally on Windows

### Install

Install [Git for Windows](https://git-scm.com/downloads) and [Docker Desktop](https://docs.docker.com/get-docker/desktop/). Start Docker Desktop and wait for it to say it is running. Docker Desktop includes Docker Compose, so Node.js and PostgreSQL do not need to be installed for this setup. Install VS Code if you want to edit the project.

### Get the project

If the repository is private, the owner must first invite your GitHub account as a collaborator. In PowerShell, run:

```powershell
git clone https://github.com/kyowasagi/Projet-ACQL.git
cd Projet-ACQL
code .
```

### Set up and start it

From the project folder, copy the example environment file and create a unique session secret:

```powershell
Copy-Item .env.example .env
$secret = [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')
(Get-Content .env) -replace '^SESSION_SECRET=.*$', "SESSION_SECRET=$secret" | Set-Content .env -Encoding ascii
```

Start the website and database:

```powershell
docker compose up -d --build
docker compose ps
```

Wait for the database to show **healthy** and the app to show **Up**. The database setup runs automatically. Open [http://localhost:3000](http://localhost:3000), then choose **Account → Create account** to make a local account. The parking listings are sample data for testing.

### Stop, restart, or inspect it

Run these commands from the project folder:

```powershell
docker compose logs --tail=80 app  # view app errors
docker compose down                # stop app and database; keep local data
docker compose up -d                # start them again later
docker compose up -d --build        # rebuild after pulling code changes
```

Each teammate has a separate local database. Do not share `.env` or commit it to GitHub. To intentionally erase local accounts and data too, use `docker compose down -v`.

## Accounts and administrator

Register through **Account → Create account**. A normal account can reserve, cancel future reservations, and submit one pending resident application. To grant a trusted account administrator rights in the Docker setup, run from the repository folder after the account has registered:

```powershell
docker compose exec app node scripts/promote-admin.js person@example.com
```

Replace the email with that registered account's email. The admin tool is intentionally a command, not a public registration option. Never commit `.env` or put production secrets in GitHub.

## Deploy with Docker

Build and run the `Dockerfile` on a host that supports Docker and has a managed PostgreSQL 16 database with PostGIS enabled. Configure `DATABASE_URL`, a long random `SESSION_SECRET`, `NODE_ENV=production`, and `PORT` as the host’s secret/environment settings. Set `PGSSL=true` when required by your database vendor. Attach a persistent managed database; do not use the compose database for a public production deployment. The container runs migrations at startup. Use HTTPS at the host, a real backup policy, and a custom domain if desired.

`docker-compose.yml` is for local development only. GitHub stores source and runs optional automation; GitHub Pages cannot host this Node API. To publish, push this repository to GitHub, create a Docker-capable web service at your chosen host, connect the repo, configure the environment variables above, and deploy. No hosting account is connected to this workspace, so no public deployment has been created.

## Current limitations before real-world launch

- The sample parking rows are not a live operator or sensor feed. Replace/refresh them through an authenticated partner integration before advertising availability.
- Card payment is not enabled. The earlier mock-pay behavior has been removed. Choose a payment provider supported in the operating country, create its merchant account, and implement signed webhooks/idempotency before accepting money. Never collect or store card numbers directly.
- Resident proofs can be submitted as PDF/PNG/JPEG (up to 5 MB), are accessible only to admins while a request is pending, and are deleted when it is approved or rejected. Resident addresses and account records still need an approved retention/deletion policy and privacy notices before production use. The 10-minute reminder is a local browser notification that only works while the reservations page stays open; there is no remote push service or extension/payment flow.
- Rate limits are basic in-process limits; use a shared store when horizontally scaling. Add CSRF protection if auth moves cross-site or cookies change, and configure secure proxy behavior for the host.
- Review privacy, local data-protection, consumer, tax, and parking rules with the project owner before serving real customers. The app is a deployable technical MVP, not an already integrated city service.

## Requirements status

| Requirement | Current state |
| --- | --- |
| Nearby street and garage availability | Search and filters work against sample/test rows. There is no live sensor/operator feed or real-time map, so live availability and no-delay updates are not met. |
| Reserve a space | Reservations lock inventory transactionally for test rows. Production inventory needs a trusted operator feed and reservation integration. |
| Pay by card and report declines | Not implemented. The app does not collect or store card numbers. Add a supported payment provider with hosted/tokenized checkout and signed webhook handling before taking payments. |
| Resident 50% discount and agent approval | Address plus proof upload and admin approval are implemented. The proof is deleted after a decision; production still needs a documented privacy/retention policy. |
| Ten-minute warning and remote extension | Browser reminders work only while the page is open. Remote push and extension are not implemented. |
| 10,000 simultaneous users and uninterrupted peak service | Not met or load-tested. Local Compose runs one app instance and one database; a production architecture, capacity testing, monitoring, backups, and a defined availability target are required. |
| Personal data and card safety | Card data is not collected. The prototype uses password hashing, HTTP-only sessions, and admin-only proof downloads, but these measures alone do not establish GDPR compliance. |

## Useful commands

```powershell
npm.cmd test
docker compose up -d --build
docker compose ps
docker compose logs --tail=80 app
docker compose down
```

### GitHub collaboration

Make a feature branch, commit, and open a pull request. Do not commit `.env`, payment secrets, database credentials, or real resident information. Use issues to track the live feed, payment adapter, reminders, privacy requirements, and production operations.
