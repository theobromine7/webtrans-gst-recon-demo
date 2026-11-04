# Releasing the app (versions, MAJOR / MINOR updates)

One app (`com.rafai.WebTransV2`) serves every client; each client only has its own API (`ServiceUrl` in the common
registry DB `WEBTRANS_API`). So an app release applies to **all** clients.

| Type | Users below it | Use for |
|---|---|---|
| **MAJOR** | **Blocked** with "Update required" until they install it | changes the APIs / data depend on, security fixes |
| **MINOR** | Offered the update once ("Update" / "Later"); the app keeps working | everything else |

## Where versions live
- **`app-versions.json`**: every build, oldest first. The **last entry is the build being made**, and it is the single
  source of truth for **both** platforms:
  - **Android**: `android/app/build.gradle` reads `versionCode` / `versionName` from it live at build time.
  - **iOS**: `scripts/sync-ios-version.mjs` writes them into `ios/App/App.xcodeproj/project.pbxproj`
    (`CURRENT_PROJECT_VERSION` / `MARKETING_VERSION`). `new-release.mjs` runs it for you, so one release updates both.

  Never hand-edit the version numbers in Gradle or Xcode — change `app-versions.json` instead.
- **`04-DevProjects/WebTransRegistrationApi/sql/`**: one SQL file per release (`NNN_app_release_<name>_<TYPE>.sql`, next to
  `001_...`, `002_...`), generated with it.
- **`WEBTRANS_API`** (common DB, `04-DevProjects/WebTransRegistrationApi/sql/002_app_update_versions.sql`):
  - `TBL_APP_RELEASE`: the releases. Only rows with `IsLive = 1` count.
  - `TBL_APP_INSTALL`, `VW_CLIENT_APP_VERSIONS` and `TBL_CLIENT.AppLast*`: which client runs which version. The app
    reports its version on each check.

## Steps
1. `node scripts/new-release.mjs minor "What changed, in words users understand"`, or `major "..."`.
   This adds the entry to `app-versions.json`, stamps the iOS project (`sync-ios-version.mjs`), and writes
   `04-DevProjects/WebTransRegistrationApi/sql/NNN_app_release_<name>_<TYPE>.sql`.
2. Build **Android**:
   ```bash
   npx ng build --configuration production
   npx cap sync android
   cd android && ./gradlew clean bundleRelease assembleRelease
   ```
   Build **iOS** (version already stamped by step 1; re-run `node scripts/sync-ios-version.mjs` first if the pbxproj drifted):
   ```bash
   npx ng build --configuration production
   npx cap sync ios
   open ios/App/App.xcworkspace   # then Product ▸ Archive ▸ Distribute to App Store Connect
   ```
3. Upload `android/app/build/outputs/bundle/release/app-release.aab` to Play Console, and the iOS archive to App Store Connect.
4. Run the generated SQL file on `WEBTRANS_API`. This inserts the release with `IsLive = 0`, so nobody is told yet.
5. **After Play shows the version as published** (rollout 100%), run the `UPDATE ... SET IsLive = 1` line from that file.
   - **Never make a MAJOR live before Play serves it.** Users would be blocked with nothing to update to.
   - **To pull a bad release:** `UPDATE dbo.TBL_APP_RELEASE SET IsLive = 0 WHERE VersionCode = <n>`.
6. Commit `app-versions.json`, and keep the new SQL file with the registry scripts.

## Checking who is on what
```sql
SELECT * FROM dbo.VW_CLIENT_APP_VERSIONS ORDER BY ClientCode, VersionCode;  -- installs per client and version
SELECT ClientCode, AppLastVersionName, AppLastSeenOn FROM dbo.TBL_CLIENT;    -- last version seen per client
```
Builds before 1.1.0 (versionCode 2) have no update check, so they never appear here and can't be blocked.

## How the app behaves
- **When it checks:** on start, and on resume at most every 30 minutes. It sends the client code, a random install
  id and its versionCode to `POST /api/v1/app/update-check` on the registry API.
- **MAJOR:** a full-screen "Update required" block covers the app. "Update now" opens the Play Store and back exits.
  The block is remembered, so going offline doesn't lift it; it clears once the new build is installed.
- **MINOR:** a dialog offers the update. "Later" skips that version for good, and the next MINOR is offered again.
- **If the registry can't be reached:** the app carries on (except for a remembered MAJOR block).
