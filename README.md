# Gestion de Locations Immobilières

Ce projet est une application de gestion des données relatives aux locations immobilières. Il utilise une architecture DAO (Data Access Object) pour gérer les interactions avec une base de données Oracle. Les différentes entités du projet (Locataire, Logement, Bail, etc.) sont manipulées via des classes DAO spécifiques, permettant une gestion structurée et évolutive des données.

---

## Table des matières

- [Prérequis](#prérequis)
- [Installation](#installation)
- [Architecture](#architecture)
- [Auteurs](#auteurs)

---

## Prérequis

Avant de commencer, assurez-vous d'avoir les éléments suivants installés sur votre machine :

- **Java** (JDK 8 ou version supérieure) : Java 17 utilisé
- **Apache Maven** (pour la gestion des dépendances)
- **Oracle Database** (ou une instance de base de données compatible)
- **Oracle JDBC Driver** (inclus dans le projet via la classe `CictOracleDataSource`)

---

## Installation

1. Clonez le dépôt :
   ```bash
   git clone https://github.com/votre-utilisateur/votre-projet.git
   ```

2. Accédez au dossier du projet :
    ```bash
   cd votre-projet
   ```
   
3. Compilez le projet avec Maven :
    ```bash
   mvn clean install
   ```
PS : Vous devrez dézipper le dossier src (trop volumineux pour un dépôt classique)

---

## Architecture
Le projet suit une architecture DAO, divisée en plusieurs composants :

- **Modèle** : Définit les entités principales (e.g., `Locataire`, `Logement`, `Bail`, etc.).
- **DAO** : Fournit une abstraction pour interagir avec la base de données.
- **Requêtes** : Contient des classes dédiées aux requêtes SQL spécifiques.
- **Utilitaires** : Classes utilitaires comme `CictOracleDataSource` pour la gestion de la connexion.


---
## Auteurs
- **Équipe n°2** composée de 5 membres :

  - [Adam El-Hirch Hachoum](https://gitlab.info.iut-tlse3.fr/lhd5202a)
  - [Malek Le Velly](https://gitlab.info.iut-tlse3.fr/lvm5241a)
  - [Scott Michelon](https://gitlab.info.iut-tlse3.fr/mcs4885a)
  - [Ewen Montout](https://gitlab.info.iut-tlse3.fr/mnw5134a)
  - [Natalia Ros](https://gitlab.info.iut-tlse3.fr/rsn5211a)

