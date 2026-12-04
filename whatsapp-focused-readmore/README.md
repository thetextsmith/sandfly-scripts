# WhatsApp Focused Read More Expander

This script solves a specific frustration when reading long forwarded articles and digests in WhatsApp with a screen reader: **interrupted reading caused by inline "Read more" links.**

## What It Does

* **Focused-Message Scope:** Expands `"Read more"` spans inside the currently focused WhatsApp message only, leaving surrounding chat messages untouched.
* **Multi-Section Expansion:** Handles long multi-part digests (containing up to 20 cascading `"Read more"` links) in a single pass so you can read the entire article continuously.
* **Zero Gestures Required:** Runs automatically when active in WhatsApp without claiming any touch gestures or keyboard shortcuts.

## Setup & Usage

1. Install **WhatsApp Focused Read More Expander** from `github.com/thetextsmith/sandfly-scripts` under **SandFly Settings > Scripts > Sources**.
2. Open **SandFly Settings > Scripts**, tap the script, and toggle it **On**.
3. Ensure its app scope is limited to **WhatsApp** (`com.whatsapp`) so it stays idle in all other apps.
4. Open any WhatsApp chat and focus a long message—all `"Read more"` items inside that message expand silently.
