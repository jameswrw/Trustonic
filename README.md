# Request Help demo

This project demonstrates a tenant-configured Request Help screen. The app loads its bundled or last saved configuration, refreshes it through a simulated service, and keeps the configuration used by an open Request Help screen unchanged until that screen is opened again.

## Build and test

1. Open `Trustonic.xcodeproj` in Xcode with an iOS 27.2 simulator SDK.
2. Select the **Trustonic** scheme and an iOS simulator.
3. Build and run with **Product > Run**. Run the app and package tests included in the project with **Product > Test**.

The AppCore package can also be opened and tested on its own using its `Package.swift`. Its tests cover configuration validation, action selection, language fallback, refresh ordering, and opening behavior. The project also includes an integration test that exercises loading, refresh, persistence, language fallback, and a fake opener together.

## Using the demo

Select a scenario on the demo screen. Selecting it requests a new configuration; wait for **Updating Config** to disappear, then open **Request help**. Pull down on the demo screen to request another refresh. The event log shows whether a refresh was applied, ignored, or rejected, and records ignored repeated taps. It does not include URLs, phone numbers, or bundle IDs.

Note that pull to refresh and selecting a new test config from the Help Demo screen radiobuttons will show an updated config being applied (assuming it is not corrupt, and is a newer version). My reading of "*A new config takes effect the next time the screen opens, never while it's showing.*" from the spec is that the subsequent Request Help screen will never show a confg change whilst it is showing, and it won't because it caches and uses the config that existed when the Request Help screen was opened.

The config updates on radiobutton selection to follow the rule "*Picking a config delivers it through the mock service, so it goes through the same refresh rules as a real update*". The only special casing is that the version of the config requested from the mock service will be sufficient to allow an update to be accepted.

Long-press **Help Demo** to open the debug settings. There you can:

- Select a valid response, invalid JSON, or a response missing its default-language strings. After selecting an invalid response, pull to refresh and inspect the rejection in the event log; the last good configuration remains in use. Set the response back to valid to resume applying updates.
- Change the requested version or reset the applied configuration to version 1. Ordinary refreshes only apply versions newer than the saved version; the reset is a deliberate debug exception.
- Simulate the partner app being installed. This logs a simulated open instead of launching a real partner app.
- Change the response speed. The tortoise end corresponds to a 2,000 ms delay and the hare end to a 100 ms delay.

The debug response choice overrides the selected scenario until it is set back to valid. To try Spanish, make Spanish a preferred device language in the simulator's **Settings > General > Language & Region**. The missing-translation scenario omits the Spanish install-button text, so that text falls back to English. A preferred language absent from the configuration falls back to the configured default language; changing the region alone does not necessarily change the preferred language.

## Mock service and opening URLs

`APIConfigService` uses `APIClient` and `URLSession`. The app registers `MockURLProtocol`, which supplies local configuration fixtures and applies the version, response type, and delay selected in the demo. No real config network service is needed. Invalid JSON and a missing default language are supplied as actual invalid responses and go through the same validation path as other refreshes.

Opening is abstracted by `HelpOpener`. The system implementation opens partner-app and phone URLs using the platform, and the help page appears inside the app. On the simulator, App Store opening is faked, but an event is logged. The in-app App Store product-page attempt is currently simulated as a failure on all targets, so the fallback opens the product URL or App Store home on a device. The installed-app debug switch simulates a successful partner-app open.

Refresh requests can overlap, and the configuration manager checks their versions when each completes. To demonstrate an older response finishing last, reset the applied config to version 1, set a slow response and version 6 in the debug menu, then pull to refresh. While it is pending, set a fast response and version 8 and pull again. Version 8 is applied and version 6 is logged as ignored. Request Help opens immediately using the current saved config, even while a refresh is pending.

## AI tools

OpenAI Codex, including its Xcode coding assistant and verification agents, was used to inspect the exercise and project, implement and refine the app and tests, troubleshoot behavior, and help prepare this documentation.

I tried to use AI as a tool as I would for any other app. I like to get the basic structure of the app correct myself, rather than allow AI to dictate it. I also review anything it does. One example would be validation of app store IDs. I wrote an initial attempt, and AI found some edge cases (in reality weird ones like accepting negative ids, or rejecting valid strings of digits that exceeded Int.max). AI's validation checked if characters lay within the ASCII range for 0-9. I rejected this as cryptic, and used the CharacterSet solution used in the app. 

AI was very eager to write tests, and I was happy to let it. However, the initial tests were written by hand. Indeed, the oldest code was AppStore, and followed a TDD approach, as there was no UI at that stage. As a rule of thumb tests that were initiated by me \``named like this test`\`() and AI generated ones `followThisPatternTest()`.
