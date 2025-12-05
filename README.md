# mobile2025

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# Mobile Music – Application Flutter

Application mobile Flutter pour **découvrir des musiques YouTube**, les ajouter aux
favoris, donner des **avis (notes & commentaires texte)** et consulter des
**statistiques** sur les contenus.

Ce dépôt correspond au projet `MobileProject-gestion-user` / `mobile-music`.

---

## ✨ Fonctionnalités principales

- Découverte de musiques YouTube (écran *DiscoverMusicScreen*)
- Ajout de musiques aux **favoris**
- Module d’**avis** sur chaque contenu :
  - réactions / notes
  - commentaire texte (ex. « super musique »)
- Consultation de la **liste des avis** pour un contenu
- Écran **statistiques** (vues, likes, top contenus)
- Lecture des vidéos via une page lecteur YouTube (*YoutubePlayerPage*)

---

## 🧱 Structure du projet

Quelques dossiers importants :

- `lib/`
  - `Screens/` : écrans de l’application (découverte, favoris, stats, etc.)
  - `Services/` : services (ex. accès base de données, service YouTube, …)
  - `Entites/` : entités métier (par ex. `Content`, `User`, …)
- `assets/` : ressources (images, sons…)

Le projet suit la structure standard d’une application Flutter, avec un point
d’entrée dans `lib/main.dart`.

---

## 🚀 Démarrage rapide

Prérequis :

- Flutter installé (SDK + outils en ligne de commande)
- Un émulateur ou un appareil physique Android/iOS configuré

### Installation des dépendances

Dans le dossier du projet :

```bash
flutter pub get
```

### Lancer l’application

Toujours à la racine du projet :

```bash
flutter run
```

Flutter détectera automatiquement les appareils / émulateurs disponibles et
lancera l’app.

---

## 🧪 Tests

Les tests se trouvent dans le dossier `test/`. Pour exécuter l’ensemble :

```bash
flutter test
```

---

## 📄 Licence

Projet académique / personnel. Adapter la section licence si nécessaire avant
une utilisation en production.
