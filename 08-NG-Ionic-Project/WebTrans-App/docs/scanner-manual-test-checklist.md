# Scanner — manual test checklist (real Android phone)

Every scan button now goes through `ScannerService` (`src/framework/scannerServices`).
Run this on a phone with the new build installed. Tick each cell.

## Scan buttons

| # | Screen | Button | Scan this | Expected result |
|---|--------|--------|-----------|-----------------|
| 1 | CN Entry | QR icon beside "Eway Bill No" | E-way bill QR or barcode | Number filled in and the bill is fetched |
| 2 | CN List | QR icon in the toolbar | CN box QR (`LR-2/5`) or LR sticker | List is filtered to that CN |
| 3 | Short GC List | QR icon in the toolbar | LR or DWB sticker | LR sticker filters the list; a DWB "Invoice copy" opens the print |
| 4 | Delivery Entry | QR icon beside "LR No" | LR sticker / box QR | LR is added to the delivery |
| 5 | Home | QR icon in the search bar | Any LR / CN sticker | That CN opens in CN Entry; an unknown LR shows "LR not found" |
| 6 | DRS List | QR icon in the toolbar | DRS sheet QR | List is searched for that DRS |
| 7 | GDM Entry | Camera Scan | Package stickers | In-app camera, continuous counting (unchanged) |
| 8 | DRS Entry | Camera Scan | Package stickers | In-app camera, continuous counting (unchanged) |

## States to test

Buttons 1–6 use Google's scanner screen. It needs the Google scanner module and **no** camera permission.
Buttons 7–8 use the in-app camera. They need camera permission and **no** module.

| State | How to set it up | Buttons | Expected |
|-------|------------------|---------|----------|
| A. Module installed | Normal phone | 1–6 | Scanner opens straight away, no sheet |
| B. Module missing | Phone where the scanner never ran (fresh device / emulator with Play services), or clear Google Play services storage | 1–6 | "Preparing scanner…" sheet with % progress, then the scanner opens by itself |
| C. Module missing + offline | State B with airplane mode on | 1–6 | "Scanner could not be set up — You are offline" with Try again. Turn the network on, tap Try again: it downloads, then scans |
| D. Back during download | State B, press Android back on the sheet | 1–6 | Sheet closes, nothing else happens. Tapping Scan again continues/finishes the download |
| E. Two taps | State B, tap the scan button twice quickly | 1–6 | One sheet, one download, one scanner |
| F. Cancel scanning | Open the scanner, press back | 1–8 | Returns to the page with no error message |
| G. Second scan same session | After a successful scan | 1–6 | Opens immediately (module remembered) |
| H. Permission first time | Fresh install, never asked | 7–8 | "Camera access" explanation → Continue → Android dialog → Allow → camera opens |
| I. Permission denied once | Deny in the Android dialog | 7–8 | "Camera access denied" with Try again; Try again shows the Android dialog again |
| J. Permission permanently denied | Deny twice / "Don't ask again" | 7–8 | "Camera access is turned off" with Open settings → app settings page opens |
| K. No Google Play services | Device without Play services (if available) | 1–6 | "This device needs Google Play services…" |
| M. Beep | Media volume up; scan any code | 1–8 | One short beep as soon as a code is read (1–6, even if the page then rejects the value); 7–8 beep per counted package, then "Scanned". No beep on cancel. Media volume at 0 = silent |
| L. Camera cleanup | Start Camera Scan (7–8), tap "Done scanning" | 7–8 | Camera stops, page is visible again (not transparent) |

## Install-time download (manifest)

`AndroidManifest.xml` declares `com.google.mlkit.vision.DEPENDENCIES = barcode_ui`, so Play
services should download the scanner module when the app is installed from the Play Store
(or updated). For a sideloaded APK this may not happen, which is why state B still matters.
