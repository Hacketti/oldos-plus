# OldOS Plus

An add-on for [The OldOS Project](https://github.com/zzanehip/The-OldOS-Project) by Zane Kleinberg (CC BY 4.0). This repository holds only the changes. GitHub's Mac downloads OldOS, applies them and builds the app.

## What it adds

- **Messages:** write to a contact in OldOS and send through Apple's message sheet, which uses iMessage when it can. New texts appear too, once you set up the automation below.
- **Home Screen apps:** Safari's Add to Home Screen, and icons for real apps from the App Store. Hold an icon and tap the X to delete it.
- **Alerts:** banners for low battery and upcoming calendar events, plus OldOS's own clock alarms and timers.
- **Weather:** a page for your current location.
- **Settings:** the name of your Wi-Fi network.
- **Contacts:** updates when a contact changes on the phone.

YouTube, Clock and Calculator come from OldOS's own latest source.

## Install from a Mac (easiest)

1. Install Xcode from the Mac App Store. Open it once and let it install the iOS part.
2. In Terminal, run:

   ```
   curl -fsSL https://raw.githubusercontent.com/Hacketti/oldos-plus/main/mac-setup.sh | bash
   ```

3. The script leaves `OldOS-Plus.ipa` in the `OldOS-Plus` folder in your home folder.
   - **Xcode older than your iPhone's iOS:** install the `.ipa` with Sideloadly, signed with your paid developer account.
   - **Xcode as new as your iPhone's iOS:** the project opens in Xcode. Choose the **OldOS** target, then **Signing & Capabilities**, pick your paid team, plug in the iPhone and press the play button.

Run the same line again whenever the code changes.

## Build it without a Mac

1. Open the **Actions** tab and choose **Build OldOS Plus**.
2. Click **Run workflow** if it hasn't started.
3. When it has a green check, open it and download **OldOS-Plus** under Artifacts.
4. Unzip it to get `OldOS-Plus.ipa`.

If it has a red X, the errors are listed on the run's page.

## Install that build

Open `OldOS-Plus.ipa` in Sideloadly and sign it with your paid developer account.

If Settings shows no Wi-Fi name, open Certificates, Identifiers & Profiles at developer.apple.com, find this app's identifier, tick **Access Wi-Fi Information**, save, and install again.

## Receive texts in OldOS

Set up two automations in Apple's Shortcuts app. Both run the same action. OldOS ignores duplicates, so it's fine when both catch a text.

1. **Anyone, any text with a space.** Trigger: Message. In the message field, type one space.
2. **Your contacts, every text,** including one-word replies and emoji. Trigger: Message. Under Sender, pick your contacts, and leave the message field empty.

Together they miss only texts with no space from people who aren't in the second automation. To catch most of those, add more automations with a single common letter, such as `e` or `a`, in the message field.

**On iOS 27:** Shortcuts > Library > Automation > **+** > Message. Keep Automation on and Confirm Before Run off.

**On iOS 26:** Shortcuts > Automation > **+** > Message. Choose **Run Immediately**, and turn off Notify When Run.

Then add the action **Add Message to OldOS** and fill in its fields:

| Field | iOS 27 | iOS 26 |
| --- | --- | --- |
| Message | Message | Shortcut Input |
| Phone Number | Message, then tap it and choose Sender | Shortcut Input, then tap it and choose Phone Number |
| Contact | Message, then tap it and choose Name | Shortcut Input, then tap it and choose Contact |

## Known limits

- Old conversations can't be imported, because iOS doesn't let any app read your message history.
- Group texts land in the thread of whoever sent them. Photos and reactions may not come through.
- iOS doesn't let any app read other apps' notifications.
- Mail can't sign in to Google in this build. OldOS's public source leaves out the developer's Google key.
