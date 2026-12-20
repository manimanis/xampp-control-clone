# XAMPP Control Panel v3.4.0

[🇫🇷 Français](#français) | [🇬🇧 English](#english)

---

<a name="français"></a>
## 🇫🇷 Français

Panneau de contrôle XAMPP modernisé (version **3.4.0**), porté pour **Free Pascal (FPC 3.2.2)** et **Lazarus (4.6)** tout en conservant la compatibilité Delphi.

### Fonctionnalités principales

- **Gestion ciblée Apache & MySQL** :
  - Démarrage / arrêt des modules, installation et désinstallation en tant que service Windows.
  - Accès rapide aux fichiers de configuration (`Config`), aux journaux (`Logs`), au dossier `htdocs`, à la racine Web (`Web Root`) et à `phpMyAdmin`.
  - Activation/désactivation dynamique des boutons selon l'état réel d'Apache et de MySQL (`Web Root` dépend d'Apache, `Exporter BD` / `Importer BD` dépendent de MySQL, `phpMyAdmin` dépend des deux).
  - Suppression des modules hérités inutilisés (FileZilla, Mercury, Tomcat) et des boutons secondaires (`SCM`, `Shell`, `Netstat`).

- **Export / Import de bases de données (`.sql`)** :
  - Fenêtre dédiée pour sélectionner une ou plusieurs bases MySQL à exporter via `mysqldump.exe`, ou importer un fichier `.sql` via `mysql.exe`.
  - Prise en compte automatique du port MySQL configuré dans les paramètres (`ServicePorts.MySQL`).
  - Sélection par cases à cocher natives (`TCheckBox` dans un `TScrollBox`) avec boutons *Tout sélectionner*, *Tout désélectionner* et *Actualiser*.

- **Archivage complet (`.zip`)** :
  - Création d'archives ZIP (`TZipper`) combinant les dossiers de travail sélectionnés dans `htdocs\` et les exports `.sql` des bases MySQL sélectionnées.
  - Option de nettoyage après archivage (case à cocher + confirmation explicite avant suppression des dossiers et `DROP DATABASE`).

- **Interface modernisée** :
  - **Mode clair / Mode sombre** (`Dark Mode`) configurable dans *Configuration* et appliqué à l'ensemble des formulaires.
  - **HiDPI** (`PerMonitorV2` via manifeste Windows et mise à l'échelle des icônes des boutons).
  - **Journal coloré et aligné** : composant `RichEdit` Win32 (`RICHEDIT50W`) avec tabulations par colonnes et couleurs par niveau de message.
  - **Instance unique** : empêche le lancement simultané de plusieurs copies du panneau de contrôle.

- **Multilingue (4 langues)** :
  - Anglais (`en`), Allemand (`de`), Français (`fr`) et Arabe (`ar`, avec drapeau tunisien).
  - Traduction complète de tous les formulaires et messages dynamiques via `gnugettext.pas` et les fichiers `.mo` dans `locale\`.

### Compilation & Déploiement

#### Prérequis
- **Free Pascal 3.2.2** et **Lazarus 4.6** installés dans `C:\lazarus`.

#### 1. Via le script batch (recommandé)
Exécuter depuis la racine du dépôt :
```bat
src\xampp-control-panel\build_fpc.bat
```
Ce script :
1. Compile `src\xampp-control-panel\xampp_control3.dpr` avec les options d'optimisation (`-O2 -CX -XX -Xs`) pour générer `src\xampp-control-panel\xampp_control3.exe`.
2. Copie automatiquement `xampp_control3.exe` et le dossier `locale\` dans `C:\xampp-school` et `C:\xampp-school2` (si ces dossiers existent).

#### 2. Via Lazarus / `lazbuild`
Ouvrir `src\xampp-control-panel\xampp_control3.lpi` dans Lazarus, ou lancer en ligne de commande :
```bat
C:\lazarus\lazbuild.exe src\xampp-control-panel\xampp_control3.lpi
```

> **Note :** Pour que les traductions fonctionnent, le dossier `locale\` doit toujours accompagner `xampp_control3.exe`.

### Structure du projet

```text
src/xampp-control-panel/
├── build_fpc.bat              # Script de compilation FPC et de déploiement
├── xampp_control3.dpr         # Point d'entrée principal (instance unique, i18n)
├── xampp_control3.lpi         # Projet Lazarus
├── uMain.pas / .lfm           # Fenêtre principale (Apache, MySQL, journal RichEdit)
├── uExportDB.pas / .lfm       # Export et import de bases de données (.sql)
├── uArchive.pas / .lfm        # Archivage ZIP (htdocs + bases MySQL)
├── uConfig.pas / .lfm         # Configuration générale et Mode sombre
├── uLanguage.pas / .lfm/.dfm  # Sélection de la langue (en, de, fr, ar)
├── uServiceSettings.pas/.lfm  # Paramètres des services et ports (Apache, MySQL)
├── uConfigUserDefined.pas/.lfm# Fichiers de configuration/journaux personnalisés
├── uLogOptions.pas / .lfm     # Police et taille du journal
├── uHelp.pas / .lfm           # À propos et aide
├── uTools.pas                 # Thème clair/sombre, HiDPI, helpers UI et configuration
├── uFpcCompat.pas             # Couche de compatibilité FPC/Win32 (RichEdit, version)
├── gnugettext.pas             # Internationalisation adaptée pour FPC/LCL
├── gfx/                       # Icônes et drapeaux (.bmp, .png, .jpg, .ico)
└── locale/                    # Traductions (.po / .mo) : en, de, fr, ar
```

### Crédits

- Programmé par **Steffen Strueber**
- Amélioré par **hackattack142**
- Modernisé par **Mohamed Anis MANI**

---

<a name="english"></a>
## 🇬🇧 English

Modernized XAMPP Control Panel (**v3.4.0**), ported to **Free Pascal (FPC 3.2.2)** and **Lazarus (4.6)** while preserving Delphi compatibility.

### Key Features

- **Focused Apache & MySQL Management**:
  - Start/Stop modules, install/uninstall Windows services.
  - Quick access to configuration files (`Config`), log files (`Logs`), `htdocs` folder, `Web Root`, and `phpMyAdmin`.
  - Dynamic button states synchronized with Apache and MySQL status (`Web Root` depends on Apache, `Export DB` / `Import DB` depend on MySQL, `phpMyAdmin` depends on both).
  - Removed legacy modules (FileZilla, Mercury, Tomcat) and unused buttons (`SCM`, `Shell`, `Netstat`).

- **Database Export & Import (`.sql`)**:
  - Dedicated dialog to select one or more MySQL databases to export via `mysqldump.exe`, or import a `.sql` file via `mysql.exe`.
  - Automatically uses the configured MySQL port (`ServicePorts.MySQL`).
  - Native checkboxes (`TCheckBox` inside a `TScrollBox`) with *Select All*, *Deselect All*, and *Refresh* actions.

- **Project & Database ZIP Archiving (`.zip`)**:
  - Creates `.zip` archives (`TZipper`) combining selected `htdocs\` working folders and `.sql` dumps of selected MySQL databases.
  - Optional post-archive cleanup (checkbox + explicit confirmation before deleting folders and running `DROP DATABASE`).

- **Modernized UI**:
  - **Light / Dark Mode** configurable in *Configuration* and applied across all dialogs.
  - **HiDPI** support (`PerMonitorV2` Windows manifest and HiDPI-scaled button icons).
  - **Colored & Aligned Log**: Win32 `RICHEDIT50W` control with column tab-stops and color-coded log levels.
  - **Single-Instance Guard**: prevents launching multiple copies of the Control Panel simultaneously.

- **Multilingual (4 Languages)**:
  - English (`en`), German (`de`), French (`fr`), and Arabic (`ar`, with Tunisian flag).
  - Full translation of all forms and runtime messages via `gnugettext.pas` and `.mo` catalogs in `locale\`.

### Build & Deployment

#### Prerequisites
- **Free Pascal 3.2.2** and **Lazarus 4.6** installed in `C:\lazarus`.

#### 1. Using the batch script (recommended)
Run from the repository root:
```bat
src\xampp-control-panel\build_fpc.bat
```
This script:
1. Compiles `src\xampp-control-panel\xampp_control3.dpr` with size/speed optimizations (`-O2 -CX -XX -Xs`) to `src\xampp-control-panel\xampp_control3.exe`.
2. Automatically copies `xampp_control3.exe` and the `locale\` folder to `C:\xampp-school` and `C:\xampp-school2` (when present).

#### 2. Using Lazarus / `lazbuild`
Open `src\xampp-control-panel\xampp_control3.lpi` in Lazarus, or run:
```bat
C:\lazarus\lazbuild.exe src\xampp-control-panel\xampp_control3.lpi
```

> **Note:** Keep the `locale\` folder alongside `xampp_control3.exe` so translations load properly.

### Project Structure

```text
src/xampp-control-panel/
├── build_fpc.bat              # FPC build and deployment script
├── xampp_control3.dpr         # Main entry point (single-instance, i18n)
├── xampp_control3.lpi         # Lazarus project file
├── uMain.pas / .lfm           # Main window (Apache, MySQL, RichEdit log)
├── uExportDB.pas / .lfm       # Database export and import dialog (.sql)
├── uArchive.pas / .lfm        # ZIP archiving dialog (htdocs + MySQL)
├── uConfig.pas / .lfm         # General settings and Dark Mode toggle
├── uLanguage.pas / .lfm/.dfm  # Language selector (en, de, fr, ar)
├── uServiceSettings.pas/.lfm  # Service and port settings (Apache, MySQL)
├── uConfigUserDefined.pas/.lfm# User-defined config/log files
├── uLogOptions.pas / .lfm     # Log font and size options
├── uHelp.pas / .lfm           # About and help dialog
├── uTools.pas                 # Light/Dark theme, HiDPI, UI helpers & config
├── uFpcCompat.pas             # FPC/Win32 compatibility layer (RichEdit, version)
├── gnugettext.pas             # Internationalization unit adapted for FPC/LCL
├── gfx/                       # Icons and flag images (.bmp, .png, .jpg, .ico)
└── locale/                    # Translations (.po / .mo): en, de, fr, ar
```

### Credits

- Programmed by **Steffen Strueber**
- Enhanced by **hackattack142**
- Modernized by **Mohamed Anis MANI**
