# The Textsmith — SandFly Scripts

Custom Lua scripts for the [SandFly Screen Reader](https://github.com/aaron-gh/sandfly) on Android, built and maintained by Ishe Chinyoka (The Textsmith).

## How to Add This Repository to SandFly

1. Open **SandFly Settings** on your Android device.
2. Navigate to **Scripts** > **Sources** > **Add Script source**.
3. Enter the repository path:
   `github.com/thetextsmith/sandfly-scripts`
4. Open the newly added source, select the script you want, and tap **Install**.
   *(Note: Third-party GitHub sources display an "unsigned" notice because only Aaron Hewitt's official repository carries SandFly's release key. Tap through to install normally.)*
5. Return to **Scripts** and ensure the installed script is toggled **On**.

## Available Scripts

### WhatsApp Clean Messages (`whatsappr_-clean_messages.lua`)
Automatically finds and expands all `"Read more"` links inside the currently focused WhatsApp message—including long multi-section digests with up to 17+ nested `"Read more"` spans—without touching neighboring messages or requiring manual taps.

### Gonemad Actions (`gonemad_actions.lua`)

This one is for the [Gonemad Music Player.](http://gonemadmusicplayer.blogspot.com/) Instead of swiping through both items and their context menu, 

* **Gonemad Actions** makes it possible to just swipe through items such as folders, artists, albums and other items from left to right in Sandfly;
* To access the menu items, simply swipe up and down to get the actions.

## License

MIT License — free to use, modify, and share with the blind and low-vision Android community.
