# OldOS Plus

An add-on for [The OldOS Project](https://github.com/zzanehip/The-OldOS-Project) by Zane Kleinberg (CC BY 4.0). This repository holds only the changes. GitHub's Mac downloads OldOS, applies them and builds the app.

## What it adds

- **Messages:** send and receive texts inside OldOS, once you set up the two shortcuts below. Sending uses iMessage when it can.
- **YouTube account:** your subscriptions, playlists, liked videos and uploads.
- **Home Screen apps:** Safari's Add to Home Screen, and real App Store apps installed without leaving OldOS. Hold an icon and tap the X to delete it.
- **iOS 4 pop-ups:** new texts, low battery and calendar events show up as the blue box from iOS 4, on the lock screen too. Other apps' notifications can as well, with a shortcut.
- **Unread counts:** a red number on Messages and Mail.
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

## Apps inside OldOS

Tap an app's price in OldOS's App Store. If the app has a good website, such as Instagram, Discord or Reddit, OldOS asks which you want:

- **Inside OldOS** runs the website full screen in OldOS, and you sign in there.
- **Real App** installs the App Store version. It always opens outside OldOS, because iOS runs App Store apps only as themselves. Tapping its icon opens the app directly. If iOS doesn't allow that, a card with an **Open** button comes up in OldOS.

Tap the price again to switch. To land back in OldOS whenever you leave a real app, make this shortcut:

1. In Shortcuts, tap Library > Automation > **+**, then Automation > **App**.
2. Choose the apps, such as Geometry Dash, and pick **Is Closed** only.
3. Turn **Confirm Before Run** off.
4. Add the action **Open App** and choose **OldOS Plus**.

It runs every time you leave those apps, even when you're heading somewhere else.

## Send texts inside OldOS

Needs iOS 27. iOS doesn't let an app send texts by itself, so OldOS posts a silent notification and Shortcuts does the sending.

1. In Shortcuts, tap Library > Automation > **+**, then Automation > **Notification**.
2. Set the app to **OldOS Plus**.
3. Add a filter: **Title** contains `OldOS Send`. **Don't skip this,** or other OldOS alerts could be sent as texts.
4. Turn **Confirm Before Run** off.
5. Add the action **Send Message**.
   - Message: Notification, then tap it and choose **Body**
   - Recipients: Notification, then tap it and choose **Subtitle**
   - Open the arrow and turn **Show Compose Sheet** off.
6. Below it, add **Confirm Message Sent in OldOS**.

The first time, allow OldOS to send notifications, and choose **Always Allow** if Shortcuts asks about sending messages.

To go back to Apple's message sheet, turn off **Send Inside OldOS** at the top of the Messages list.

## Receive texts in OldOS

Make two shortcuts. OldOS ignores duplicates, so it doesn't matter when a text sets off both.

1. In Shortcuts, tap Library > Automation > **+**, then Automation > **Message**.
2. Set the trigger:
   - **First shortcut:** Message contains, then type a single space with the space bar. This catches any text with a space, from anyone.
   - **Second shortcut:** change Message to **Sender** and pick your contacts. This catches everything from them, including "ok" and emoji.
3. Don't put both rules in one trigger, because then a text has to match both.
4. Turn **Confirm Before Run** off.
5. Add the action **Add Message to OldOS** and fill it in:
   - Message: Message
   - Phone Number: Message, then tap it and choose **Sender**
   - Contact: Message, then tap it and choose **Sender**

This misses only texts with no space from people who aren't in the second shortcut.

## Show notifications as iOS 4 pop-ups

New texts pop up in OldOS as soon as the shortcut above delivers them. **Reply** opens the conversation. Texts that arrive while OldOS is closed pop up the next time you open it.

### Hide Apple's own banners while you're in OldOS

1. In the real Settings app, open **Focus**, tap **+** and choose **Custom**. Name it OldOS.
2. Under **Apps**, allow notifications from **OldOS Plus** only. Under **People**, allow calls from anyone you want to get through.
3. Tap **Add Schedule** > **App** and choose **OldOS Plus**.

The Focus turns on when you open OldOS and off when you leave, so your normal banners come back.

### Show Instagram, Discord and other apps

Needs iOS 27 and the real app installed, with its notifications on.

1. In Shortcuts, tap Library > Automation > **+**, then Automation > **Notification**.
2. Choose the apps. **Leave out OldOS Plus and Messages.** Don't add a filter.
3. Turn **Confirm Before Run** and **Notify** off.
4. Add the action **Show Notification in OldOS**. For each box, choose Notification, then tap it and pick the matching part:
   - App: **App**
   - Title: **Title**
   - Subtitle: **Subtitle**
   - Message: **Body**

If the action isn't listed, open OldOS once, then restart the iPhone.

**View** opens the app's icon in OldOS if it has one, and otherwise the real app.

## Sign in to YouTube

Google only lets an app sign you in with a client ID. It's free, and you make it once at [console.cloud.google.com](https://console.cloud.google.com).

1. Create a project and call it `OldOS`.
2. Search for **YouTube Data API v3** and click **Enable**.
3. Open **Google Auth Platform** and get started. Enter a name and your email, and choose **External**.
4. Under **Audience**, add your own Google address as a **test user**.
5. Under **Clients**, create a client. Choose **iOS** and enter the bundle ID `com.hacketti.oldosplus`.
6. Copy the client ID, which ends in `.apps.googleusercontent.com`, and get it onto your iPhone.
7. In OldOS, open YouTube > **More** > **Sign In** > **Paste Client ID** > **Continue to Google**.

Google shows a warning that it hasn't verified the app. That's expected, because the app is your own.

While the project is in testing, Google ends the sign-in after 7 days. If **Publish app** is available under Audience, using it avoids that.

OldOS asks only to view your account. Google doesn't share watch history with other apps.

## If Settings shows "Connected" instead of your Wi-Fi name

Open Settings > Wi-Fi in OldOS. A line under the network says what's missing.

- **Location or Precise Location:** turn it on for OldOS Plus in the real Settings app.
- **Not signed with Access Wi-Fi Information:** at [developer.apple.com](https://developer.apple.com/account/resources/identifiers/list), open OldOS's identifier, tick **Access Wi-Fi Information**, save, and install again.

## Known limits

- Old conversations can't be imported, because iOS doesn't let any app read your message history.
- Group texts land in the thread of whoever sent them. Photos and reactions may not come through.
- iOS doesn't let an app read other apps' notifications directly, so they reach OldOS only through the shortcut, and only while OldOS is open.
- Mail can't sign in to Google in this build. OldOS's public source leaves out the developer's Google key.
