# android-config

My Android phone, kept in Git. One shared list, plus one folder for each system it runs on.

| To change | Edit |
|---|---|
| apps and settings on every phone | `common/` |
| a stock Pixel | `pixel/` |
| a stock Motorola | `motorola/` |
| GrapheneOS | `grapheneos/` |
| apps nobody should see here | `private.txt`, a list of names that Git ignores |

## Set up a phone

Buy it outright and unlocked. A phone on a payment plan can block USB debugging and the bootloader.

1. On GrapheneOS only, open its App Store, install Google Play and sign in.
2. In Settings, About phone, tap Build number seven times. Then turn on USB debugging in Developer options.
3. Plug it in, tap Allow, and run `./phone.sh apply`. It finds out which system this is.
4. Tap Install each time the phone shows an app.

`./phone.sh read` lists the apps on the phone that are in no list here. Check it for private ones before you copy any into a public list.

## By hand

- Open Olauncher, make it the home app and choose the words on it.
- Let only people through in Do Not Disturb.
- Sign in to apps, move the eSIM, add a fingerprint.
- If a bank app will not open, turn off USB debugging, then Developer options.

Before choosing GrapheneOS, check that your bank and government apps run on it. Tap to pay with Google Wallet does not.

## Undo

A removed app comes back with `adb shell cmd package install-existing <package>`. The grey screen is under Accessibility, Color correction.

`./test.sh` checks the script against a fake phone.
