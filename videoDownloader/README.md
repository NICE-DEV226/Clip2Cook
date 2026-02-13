# Video Downloader Module

Module Node.js simple pour télécharger des vidéos/audio depuis YouTube et TikTok.
Extrait et adapté pour fonctionner sans clés API externes complexes.

## Installation

```bash
cd videoDownloader
npm install
```

## Usage

```javascript
const { downloadVideo } = require('./index');

// Télécharger une vidéo YouTube
downloadVideo('https://www.youtube.com/watch?v=dQw4w9WgXcQ', './rickroll.mp4')
  .then(path => console.log('Succès:', path))
  .catch(err => console.error('Erreur:', err));

// Télécharger une vidéo TikTok
downloadVideo('https://www.tiktok.com/@user/video/123456789', './tiktok.mp4');

// Audio Only (Bonus)
downloadVideo('https://www.youtube.com/watch?v=VIDEO_ID', './song.mp3', { audioOnly: true });
```

## Structure

- `youtube.js`: Utilise `@distube/ytdl-core` pour gérer YouTube nativement.
- `tiktok.js`: Scrape via `lovetik.com` (service public, pas de clé requise).
- `index.js`: Point d'entrée unique.

## Notes

- YouTube: Utilise la librairie standard `@distube/ytdl-core`. Pas de dépendance API externe.
- TikTok: Utilise l'API publique `lovetik.com` pour obtenir les liens (inclut un nettoyage automatique des URL).
