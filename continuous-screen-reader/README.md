# Continuous Screen-Off Reader

This script keeps SandFly reading long articles or messages uninterrupted even after your Android display locks at the screen timeout—helping preserve battery life without requiring a 5- or 10-minute screen-on timer.

## What It Does

* **Automatic Capture on Long Text:** Whenever accessibility focus lands on a text block of **280 characters or more**, the script splits it into sequential paragraphs in memory and begins reading automatically.
* **Survives Screen Lock:** Because the paragraphs are buffered in memory, playback continues uninterrupted after your screen locks (ignoring Keyguard lock-screen focus changes).
* **Yields Immediately on Navigation:** Moving focus to a shorter UI control while the screen is unlocked cancels playback immediately, keeping normal navigation responsive.
* **Optional Transport Commands:** Registers `Pause or resume continuous reader` and `Stop continuous reader` under the script's settings page (unbound by default, so you can assign gestures or keys only if desired).

## Setup & Usage

1. Install **Continuous Screen-Off Reader** from `github.com/thetextsmith/sandfly-scripts` under **SandFly Settings > Scripts > Sources**.
2. Open **SandFly Settings > Scripts**, tap the script, and toggle it **On**.
3. Focus any long article, email, or expanded WhatsApp message—SandFly will read through all paragraphs even after the screen turns off.
