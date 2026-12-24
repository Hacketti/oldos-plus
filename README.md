# OldOS Plus

An add-on for [The OldOS Project](https://github.com/zzanehip/The-OldOS-Project) by Zane Kleinberg (CC BY 4.0). This repository holds only the changes. GitHub's Mac downloads OldOS, applies them and builds the app.

## What it adds

- **Messages:** write to a contact in OldOS and send through Apple's message sheet, which uses iMessage when it can.
- **Home Screen apps:** Safari's Add to Home Screen, and icons for real apps from the App Store. Hold an icon and tap the X to delete it.
- **Alerts:** banners for low battery and upcoming calendar events, plus OldOS's own clock alarms and timers.
- **Weather:** a page for your current location.
- **Settings:** the name of your Wi-Fi network.
- **Contacts:** updates when a contact changes on the phone.

YouTube, Clock and Calculator come from OldOS's own latest source.

## Build it

1. Open the **Actions** tab and choose **Build OldOS Plus**.
2. Click **Run workflow** if it hasn't started.
3. When it has a green check, open it and download **OldOS-Plus** under Artifacts.
4. Unzip it to get `OldOS-Plus.ipa`.

If it has a red X, the errors are listed on the run's page.

## Install it

Open `OldOS-Plus.ipa` in Sideloadly and sign it with your paid developer account.

If Settings shows no Wi-Fi name, open Certificates, Identifiers & Profiles at developer.apple.com, find this app's identifier, tick **Access Wi-Fi Information**, save, and install again.

## Known limits

- iOS doesn't let any app read your texts, so replies open in the real Messages app.
- iOS doesn't let any app read other apps' notifications.
- Mail can't sign in to Google in this build. OldOS's public source leaves out the developer's Google key.
