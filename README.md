# ICE Numbers

App Garmin Connect IQ qui affiche les numéros de tes contacts d'urgence sur la montre, sans téléphone ni Internet.

- Jusqu'à 5 contacts
- Ajout, modification et suppression directement sur la montre
- Français et anglais

Testée dans le simulateur pour la Forerunner 165 Music.

## Compiler

Il faut Java 17, le SDK Connect IQ, les fichiers de la montre (SDK Manager) et une clé de développeur.

```sh
monkeyc -f monkey.jungle -d fr165m -r -o bin/contacts.prg -y developer_key.der
```

Copie ensuite `bin/contacts.prg` dans `GARMIN/Apps` sur la montre.

## Préremplir ses contacts

Copie `resources/properties/properties.xml` dans `personal/`, remplis-le, puis compile avec `-f personal.jungle`.
Le dossier `personal/` est ignoré par Git.
