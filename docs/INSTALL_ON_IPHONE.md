# Install Dua Reminders on Your iPhone

## What You Need

- Your Mac with Xcode installed and iOS platform support. Xcode must support the iOS version installed on your phone.
- An iPhone running **iOS 17 or later**, a USB data cable, and an Apple Account.
- An internet connection for the first signing setup. The dua library and scheduled local reminders work offline afterward; source links open external websites.

You do not need a paid developer membership to test this app on your own iPhone. A free Personal Team provisioning profile expires after **7 days**, so rebuild and reinstall through Xcode when it expires. TestFlight/App Store distribution requires Apple Developer Program membership and additional distribution setup.

## Install From Xcode

1. Open `DuaReminders.xcodeproj` from this project folder.
2. Choose **DuaReminders** in the scheme selector beside the Run button. **DuaRemindersMac** is only for Mac.
3. Open **Xcode > Settings > Apple Accounts** (or **Accounts**, depending on Xcode), add your Apple Account, and complete sign-in yourself. Never share your password, verification code, or signing certificate in chat or GitHub.
4. Click the blue project icon in Xcode's navigator. Under **TARGETS**, select **DuaReminders**, then **Signing & Capabilities**. Leave **Automatically manage signing** checked and choose your Apple Account's **Personal Team**, or your paid team.
5. Keep the bundle identifier `com.mriftee.DuaReminders` unless Xcode reports it is unavailable. If unavailable, use a unique identifier such as `com.yourname.DuaReminders.personal`. Keep the same identifier for later updates so Xcode updates the existing app and preserves its local settings.
6. Connect and unlock your iPhone. Accept **Trust This Computer** and enter the phone's passcode if requested. Select your actual iPhone as the run destination, not **Any iOS Device** or an iPhone simulator. Let Xcode finish pairing and preparing the device.
7. On the iPhone, open **Settings > Privacy & Security > Developer Mode**, enable it, restart, and confirm after restarting. This option may only appear after pairing with Xcode. Developer Mode reduces device security; enable it only for development and turn it off later when you no longer need development apps.
8. With your iPhone unlocked, press **Run** (Command-R) in Xcode. Allow Xcode to create the development certificate and provisioning profile; enter your Mac password if Keychain requests signing access.
9. If iOS explicitly reports an untrusted developer, follow its trust instructions under **Settings > General > VPN & Device Management**, then run again.

The app appears on your Home Screen as **Dua Reminders** with the orange Mercy Window icon. You can disconnect the cable after installation. No DMG is used on iPhone, and an unsigned `.app` or `.ipa` is not a directly installable replacement for Xcode signing.

## Test Reminders

1. Open the app's **Reminders** tab, enable a reminder, and select **18:00 / 6:00 PM**. Its title should be **Recite Evening Duas** regardless of which reminder row you use.
2. Tap that row's bell icon and allow notifications. A test notification should arrive after five seconds. This previews the selected time's title immediately; it does not wait until 18:00 or save a daily schedule.
3. Tap **Save Reminders** to save the actual recurring schedule. To check delivery without waiting until evening, temporarily set a reminder a few minutes ahead, save, and lock the phone or return to the Home Screen.
4. If notifications are blocked, use **Notification Settings** in the app, or find Dua Reminders under the iPhone's **Settings > Notifications**. Enable Allow Notifications, banners/Lock Screen, and sounds as desired.
5. Check Focus, silent mode, notification sound settings, and Scheduled Summary if delivery is silent or delayed. These system settings can change presentation even when the app has scheduled a reminder successfully.

Reminders are local notifications, not server push notifications. No APNs key, Push Notifications capability, background execution mode, or paid membership is needed for this feature. They are scheduled separately on each device; Mac settings do not sync to the iPhone. After renewing a free development build, open the app and check the saved schedule again.

## Common Problems

- **Signing requires a development team:** Select a team for the iOS **DuaReminders** target in Signing & Capabilities, not just the Mac target.
- **Bundle identifier cannot be registered:** Use your own unique identifier as described above.
- **Phone missing or unavailable:** Unlock it, reconnect a data-capable cable, accept Trust, and check Xcode's device manager (**Device Hub** or **Window > Devices and Simulators**, depending on Xcode). Install iOS platform support from Xcode Settings if requested. Update Xcode if the phone's iOS version is newer than Xcode supports.
- **No simulator available:** In Xcode Settings, open **Components** or **Platforms** and download an iOS Simulator runtime. Select an iPhone simulator and Run. Simulator testing does not require an Apple Account, but test final notification behavior on the real phone.
- **App stops opening after about a week:** Free Personal Team signing has expired. Connect the phone and Run again using the same team and bundle identifier. Deleting the app first is unnecessary and would erase its local settings.

## Build Validation Without Signing

These commands verify compilation, but do not create a signed installable iPhone package:

```sh
xcodebuild -project DuaReminders.xcodeproj -scheme DuaReminders -configuration Release -destination 'generic/platform=iOS' -derivedDataPath build/iOSDevice CODE_SIGNING_ALLOWED=NO build
xcodebuild -project DuaReminders.xcodeproj -scheme DuaReminders -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath build/iOSSimulator CODE_SIGNING_ALLOWED=NO build
```

Run project/icon checks from the repository root on the Mac:

```sh
xcrun swift -module-cache-path /tmp/dua-module-cache Tests/iOSProjectChecks.swift
```

## Apple References

- [Run on simulated or physical devices and configure signing](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices)
- [Enable Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)
- [Free Personal Team limits and seven-day provisioning](https://developer.apple.com/help/account/basics/about-your-developer-account)
- [Schedule local notifications](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app)
