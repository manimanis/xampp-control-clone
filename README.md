# XAMPP Control Panel v3.4.0

Panneau de contrôle XAMPP modernisé et compilable avec **Free Pascal (FPC 3.2.2)** et **Lazarus (4.6)** tout en conservant la compatibilité Delphi.

## Fonctionnalités principales

- **Gestion Apache & MySQL** : démarrage/arrêt, installation en tant que service Windows, accès rapide aux fichiers de configuration et journaux, ouverture du dossier `htdocs`, de la racine Web et de `phpMyAdmin`.
- **Export / Import de bases de données (`.sql`)** : sélection des bases MySQL (avec prise en compte du port configuré) pour exporter via `mysqldump.exe` ou importer un script `.sql` via `mysql.exe`.
- **Archivage `.zip`** : création d'archives ZIP combinant les dossiers de travail (`htdocs`) et les bases de données MySQL sélectionnées, avec option de suppression après archivage.
- **Interface modernisée** : thème clair / mode sombre (`Dark Mode`), prise en charge HiDPI (`PerMonitorV2`), journal coloré avec alignement par colonnes (`RichEdit` Win32) et instance unique de l'application.
- **Multilingue** : Anglais (`en`), Allemand (`de`) et Français (`fr`).

## Compilation (FPC / Lazarus)

### Via le script batch FPC
Exécuter depuis le dépôt :
```bat
src\xampp-control-panel\build_fpc.bat
```

### Via Lazarus / `lazbuild`
Ouvrir `src\xampp-control-panel\xampp_control3.lpi` dans Lazarus, ou exécuter :
```bat
C:\lazarus\lazbuild.exe src\xampp-control-panel\xampp_control3.lpi
```

L'exécutable généré est `src\xampp-control-panel\xampp_control3.exe` (avec les traductions dans `src\xampp-control-panel\locale\`).

## Crédits

- Programmé par **Steffen Strueber**
- Amélioré par **hackattack142**
- Modernisé par **Mohamed Anis MANI**
