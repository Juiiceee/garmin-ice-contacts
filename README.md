<div align="center">

<img src="store/images/icon-500.png" width="110" alt="ICE Numbers icon">

# ICE Numbers

**Your emergency contacts' phone numbers, on your Garmin watch. No phone or internet needed.**

[Connect IQ Store](https://apps.garmin.com/en-US/apps/71c364e5-a365-497e-8fd2-36e87fb95398) · [Video](store/demo.mp4) · [Features](#features) · [Build](#build) · [Privacy](store/privacy-policy.md) · [Français](#français)

[![ICE Numbers demo](store/images/demo.gif)](store/demo.mp4)

</div>

## Why

My Garmin showed the names of my emergency contacts, but not their numbers. If your phone is dead or lost, the number is what you need.

## Screenshots

| Contacts | Full number | QR code | Keypad | Medical info |
|:---:|:---:|:---:|:---:|:---:|
| <img src="store/images/ice-1-list.png" width="150" alt="Contact list"> | <img src="store/images/ice-2-contact.png" width="150" alt="Contact page with the full number"> | <img src="store/images/ice-3-qr.png" width="150" alt="QR code"> | <img src="store/images/ice-4-keypad.png" width="150" alt="Number keypad"> | <img src="store/images/ice-5-medical.png" width="150" alt="Allergies page"> |

All names and numbers shown are fictional.

## Features

- Up to 5 contacts, with their full number
- Add, edit and delete contacts on the watch
- QR code: scan it with a phone to call the contact
- Medical info: blood type, allergies, medication
- Emergency numbers: 112 (European Union), plus 15, 17, 18 and 114 when the watch is in French
- French on a French watch, English on any other
- No permissions, no tracking, no ads

Contacts saved in Garmin Connect cannot be read by the app: enter yours once in ICE Numbers.

> [!IMPORTANT]
> The app does not place calls or alert emergency services, and it is not a medical device. Anyone who opens it on your watch can read what you entered.

## Compatibility

Builds for 76 watches, including recent Forerunner, fēnix, epix, Venu, vívoactive and Instinct models. The full list is in [`manifest.xml`](manifest.xml).

The main screens were checked in the simulator on the Forerunner 165 Music, Forerunner 255S Music, Venu 3, Venu Sq 2 and Instinct E 40 mm. The other models compile, but have not been tested one by one. If something looks wrong on yours, [open an issue](https://github.com/Juiiceee/garmin-ice-contacts/issues).

## Install

Get it from the [Connect IQ Store](https://apps.garmin.com/en-US/apps/71c364e5-a365-497e-8fd2-36e87fb95398), or build it yourself.

## Build

You need Java 17, the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/), your watch's device files (from the SDK Manager) and a developer key.

```sh
monkeyc -f monkey.jungle -d fr165m -r -o bin/contacts.prg -y developer_key.der
```

Replace `fr165m` with your watch's ID from `manifest.xml`, then copy `bin/contacts.prg` to `GARMIN/Apps` on the watch.

**Prefill your contacts (optional):** copy `resources/properties/properties.xml` into a `personal/` folder, fill it in, and build with `-f personal.jungle`. Git ignores `personal/`, so your numbers stay on your computer.

## Français

**Les numéros de tes contacts d'urgence sur ta montre Garmin, sans téléphone ni Internet.**

- Jusqu'à 5 contacts, à ajouter, modifier et supprimer sur la montre
- QR code à scanner avec un téléphone pour appeler
- Fiche médicale : groupe sanguin, allergies, traitements
- Numéros de secours : 112, 15, 17, 18 et 114

[Installer depuis le Connect IQ Store](https://apps.garmin.com/fr-FR/apps/71c364e5-a365-497e-8fd2-36e87fb95398)

L'app ne passe pas d'appel, n'alerte pas les secours et n'est pas un dispositif médical. Voir la [politique de confidentialité](store/privacy-policy.md).

---

Released under the [MIT License](LICENSE).

Independent project, not affiliated with or endorsed by Garmin.
