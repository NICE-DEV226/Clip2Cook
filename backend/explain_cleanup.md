# Explication Technique : Système de Nettoyage Automatique (Cleanup) 🧹

Dans un projet SaaS qui traite de la vidéo et de l'audio, la gestion de l'espace disque est critique. Voici comment nous avons mis en place un système de nettoyage **robuste**, **sécurisé** et **automatique**.

---

## 1. Le Concept de "Processing Context"
Pour ne rien oublier, nous utilisons une classe appelée `ProcessingContext`. Son rôle est de suivre chaque fichier créé durant le cycle de vie d'une requête (le MP4 téléchargé, le WAV extrait, etc.).

- **Comment ça marche ?** Dès qu'un service génère un fichier temporaire, son chemin est ajouté à une liste `filesToCleanup`.
- **Avantage** : On centralise la connaissance des fichiers à supprimer au lieu de disperser la logique partout.

---

## 2. Le Bloc "Finally" : La Garantie Absolue 🛡️
C'est l'élément clé pour la stabilité. Le pipeline principal est enveloppé dans une structure `try...catch...finally`.

- **`try`** : On exécute l'analyse (Download -> Transcribe -> Analyze).
- **`catch`** : On gère les erreurs si quelque chose échoue.
- **`finally`** : **Ce bloc s'exécute TOUJOURS**, que l'analyse ait réussi ou échoué. C'est ici que nous appelons le `Cleanup Service`.
- **Résultat** : Même si le serveur rencontre une erreur fatale au milieu d'une vidéo, les fichiers temporaires sont supprimés et le disque du VPS ne se remplit jamais.

---

## 3. Sécurité et Cross-Platform (Windows/Linux)
Le `Cleanup Service` n'est pas un simple "delete". Il possède des sécurités intelligentes :

1.  **Validation de Répertoire** : Avant de supprimer, le service vérifie que le fichier se trouve bien dans le dossier temporaire du système (`os.tmpdir()`). C'est une protection contre la suppression accidentelle de fichiers système ou de code source.
2.  **Indépendance de l'OS** : En utilisant `os.tmpdir()`, le code fonctionne aussi bien sur ton PC (Windows) que sur ton VPS (Linux/Ubuntu) sans rien changer.
3.  **Résilience aux Erreurs** : Si un fichier est déjà supprimé ou verrouillé, le service logue l'info mais ne fait pas planter l'application. On utilise `Promise.allSettled` pour s'assurer que si la suppression d'un fichier échoue, les autres sont quand même traités.

---

## 💡 Résumé pour ta présentation :
> "Nous avons implémenté un **système de gestion de contexte** qui suit chaque fichier temporaire. Grâce à l'utilisation systématique de blocs **finally**, nous garantissons que 100% des fichiers sont nettoyés, même en cas de crash. Enfin, une **couche de sécurité applicative** valide chaque chemin de suppression pour protéger l'intégrité du serveur."

---

### Fichiers concernés :
- `src/services/cleanup.service.js` (La logique de suppression)
- `src/services/analyzeVideo.service.js` (L'orchestration dans le bloc finally)
