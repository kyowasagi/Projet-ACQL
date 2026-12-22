# Smart Park

A student prototype for the M1 ISI ACQL mini-project. It demonstrates parking search, reservations, a mock payment flow, and resident discount requests. Parking data is sample data stored in memory.

## Requirements

- Windows 10 or 11
- Node.js 20 or newer (includes npm)
- Git, if you plan to push changes to GitHub
- VS Code (recommended)

## Install Node.js on Windows

1. Download the **LTS Windows Installer (.msi)** from [nodejs.org/en/download](https://nodejs.org/en/download).
2. Run the installer and keep the option to add Node.js to `PATH` enabled.
3. Finish installation, then close and reopen VS Code. Existing terminal windows do not refresh their `PATH` automatically.
4. In VS Code, choose **Terminal → New Terminal** and check:

   ```powershell
   node --version
   npm --version
   ```

   Both commands should print version numbers. If `node` is still not recognized, restart Windows and try again. You do not need Chocolatey if you install Node with the official MSI.

## Open and run the app

1. In VS Code choose **File → Open Folder…** and open the folder containing this README, `server.js`, and `package.json`.
2. Choose **Terminal → New Terminal**. Confirm the terminal is in the project folder. If it is not, change to it, for example:

   ```powershell
   cd "C:\Users\Administrator\Documents\Codex\2026-12-21\github-plugin-github-openai-curated-remote"
   ```

3. Start the server:

   ```powershell
   npm start
   ```

4. Open [http://localhost:3000](http://localhost:3000) in your browser.
5. Leave the terminal running while using the app. To stop the server, click its terminal and press **Ctrl+C**.

There are no third-party npm dependencies to install. If you see “address already in use,” another server is already using port 3000; stop it or start with another port:

```powershell
$env:PORT=3001
npm start
```

Then open [http://localhost:3001](http://localhost:3001).

## Run the checks

With the server stopped, run:

```powershell
npm test
```

The checks cover listing spaces, reservations/payment/cancellation, and validation of invalid requests.

## Push the project to GitHub

The files are local until you push them. In GitHub, open your `Projet-ACQL` repository and copy its HTTPS URL from **Code**. In the VS Code terminal, run these commands from this project folder:

```powershell
git status
git remote -v
```

If no remote is shown, connect this folder to the repository (adjust the URL if your owner/repo differs):

```powershell
git init
git branch -M main
git remote add origin https://github.com/kyowasagi/Projet-ACQL.git
```

If `origin` exists but points to the wrong repository, update it:

```powershell
git remote set-url origin https://github.com/kyowasagi/Projet-ACQL.git
```

Commit and push:

```powershell
git add .
git commit -m "Add Smart Park prototype"
git push -u origin main
```

Sign in to GitHub if asked. If Git reports that the remote has commits your local branch does not have, stop and resolve that history first; do not force-push. Once uploaded, collaborators with write access can clone the repo, create branches, and submit pull requests.

## What is and is not implemented

- Parking locations and availability are seeded examples near a sample city center, not a live sensor feed.
- The app has a list of nearby locations and links to OpenStreetMap; it does not render an interactive map itself.
- Reservations, mock payment status, and resident applications live only in server memory and reset when the server stops.
- “Mock pay” never asks for or stores card information. It only changes the reservation status.
- Resident requests require manual review. The demo does not yet apply the approved 50% discount to a charge.
- There is no login or authorization. Review controls are for a local classroom demo only; do not expose this server publicly.
- Parking session reminders, real payment integration, real-time sensors, production database connectivity, and deployment are not implemented.
- `database/schema.sql` is a proposed PostgreSQL/PostGIS schema. It is not currently connected to the app.

The course brief also calls for a requirements and test-tools review, requirements specification with ambiguities and acceptance criteria, application/database design, test evidence, generated code documentation, a written report, and an oral presentation. Track team roles and contributions in GitHub issues or project documentation.
