# android-config

My Google Pixel, kept in Git. The same setup on its own Android and on GrapheneOS. It is run from a laptop with [nixos-config](https://github.com/khoryz666/nixos-config), which already has all it needs.

| To change | Edit |
|---|---|
| apps to have | `apps.txt` |
| apps to remove, skipped where a phone never had them | `remove.txt` |
| settings | `settings.txt` |
| what is done by hand | `checklist.txt` |
| apps installed by hand, for reference | `phone-private-apps.txt` |
| the home screen | `home.lawnchairbackup`, see below |

![How it fits together](docs/architecture.drawio.svg)

Everything here is public, including the names of the apps installed by hand.

## Set up a phone

![Setting up a phone](docs/setup-flow.drawio.svg)

Buy it outright and unlocked. A phone on a payment plan can block USB debugging and the bootloader.

1. On GrapheneOS only, open its App Store, install Google Play and sign in.
2. In Settings, About phone, tap Build number seven times. Then turn on USB debugging in Developer options.
3. Plug it in and tap Allow. On the laptop press **Win+X** and choose **Set up phone**. It stops on any phone that is not a Pixel.
4. Tap Install each time the phone shows an app.
5. Go through the checklist. Press Enter after each line.

Set up phone runs `./phone.sh apply` in `~/Documents/android-config`, after getting the newest version from GitHub. Edits there count at once, before they are committed. If they clash with GitHub, or the laptop is offline, it says so and uses what is there.

`./phone.sh read` lists the apps on the phone that are not in `apps.txt`, by package name. The ones installed by hand are always among them. Check it for private ones before you copy any into `apps.txt`.

Before choosing GrapheneOS, check that your bank and government apps run on it. Tap to pay with Google Wallet does not.

## The home screen

Arrange it once in Lawnchair, with themed icons on and one app drawer folder for each heading in `apps.txt`. Create a backup in its settings, under More, and save it here as `home.lawnchairbackup`. Until it is here, `apply` says so and leaves the home screen to you. After that, the next phone gets the same one. That file shows which apps are on the home screen, so keep private ones off it.

## Backups

This repo holds the setup. nixos-config backs up the files. Press **Win+X** on the laptop and choose **Back up phone**, or **Move phone files** to make room. Both need File transfer on the phone, not USB debugging. [Back up an Android phone](https://khoryz666.github.io/nixos-config/everyday.html) says how, and what a backup leaves out.

In a terminal these are `backup-setup phone` and `phone move`, and Set up phone is `phone setup`.

## Undo

Turn USB debugging on again and plug the phone in. A removed app comes back with `nix shell nixpkgs#android-tools -c adb shell cmd package install-existing <package>`. The grey screen is under Accessibility, Color correction.

`./test.sh` checks the script against a fake phone.
