# android-config

My Android phone, kept in Git. The same setup on a Pixel, a Motorola and GrapheneOS.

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
3. Plug it in, tap Allow, and run `./phone.sh apply`.
4. Tap Install each time the phone shows an app.
5. Go through the checklist. Press Enter after each line.

`./phone.sh read` lists the apps on the phone that are not in `apps.txt`, by package name. The ones installed by hand are always among them. Check it for private ones before you copy any into `apps.txt`.

Before choosing GrapheneOS, check that your bank and government apps run on it. Tap to pay with Google Wallet does not.

## The home screen

Arrange it once in Lawnchair, with themed icons on and one app drawer folder for each heading in `apps.txt`. Create a backup in its settings, under More, and save it here as `home.lawnchairbackup`. Until it is here, `apply` says so and leaves the home screen to you. After that, the next phone gets the same one. That file shows which apps are on the home screen, so keep private ones off it.

## Undo

Turn USB debugging on again and plug the phone in. A removed app comes back with `nix shell nixpkgs#android-tools -c adb shell cmd package install-existing <package>`. The grey screen is under Accessibility, Color correction.

`./test.sh` checks the script against a fake phone.

A laptop that runs [nixos-config](https://github.com/khoryz666/nixos-config) can also back up a phone or move files off it. [Back up a phone](https://khoryz666.github.io/nixos-config/everyday.html) says how. That needs File transfer on the phone, not USB debugging.
