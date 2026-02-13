# 🧠 Clip2Cook – Backend Master Specification v2.0
## (Hackathon-Ready, 100% Gratuit)

**Rôle du document**  
Source de vérité unique pour le développement backend Clip2Cook.  
Adapté pour utiliser le module `videoDownloader` existant + Gemini multimodal gratuit.

---

# 1. Vision produit (résumé exécutif)

Clip2Cook transforme une **vidéo publique de cuisine** (YouTube / TikTok) en une **recette structurée fiable**.

👉 Le backend :
- Télécharge la vidéo (module existant)
- Extrait l'audio (FFmpeg)
- Analyse l'audio avec Gemini (transcription + extraction recette en une passe)
- Retourne un JSON structuré

---

# 2. Contraintes non négociables

* ❌ Aucune vidéo/audio stockée en base de données
* ❌ Aucun fichier temporaire persistant
* ❌ Aucune carte bancaire / API payante
* ✅ Backend stateless
* ✅ Nettoyage systématique du dossier `/tmp`
* ✅ JSON strict uniquement (machine-readable)
* ✅ Utilisation du module `videoDownloader` existant

---

# 3. Stack technique imposée

* **Runtime** : Node.js >= 18
* **Framework HTTP** : Fastify
* **Téléchargement vidéo** : module interne `videoDownloader` (YouTube + TikTok)
* **Audio processing** : FFmpeg (`ffmpeg-static`)
* **Transcription + LLM** : Gemini 1.5 Flash (audio multimodal, **GRATUIT**)
* **Tests** : Jest + Supertest

**Pourquoi Gemini multimodal ?**
- ✅ Accepte l'audio en entrée directe
- ✅ Fait transcription + extraction en une seule API call
- ✅ 100% gratuit (15 req/min, 1500/jour)
- ✅ Élimine le besoin d'un service STT séparé
- ✅ Réduit latence et complexité

---

# 4. Architecture logique

```
Client Flutter
   ↓ HTTP POST /analyze-video
Fastify API
   ↓
analyzeVideo.service.js (orchestrateur)
   │
   ├─→ 1. videoDownloader (module existant)
   │      ├── index.js (détection auto YouTube/TikTok)
   │      ├── youtube.js
   │      └── tiktok.js
   │      └─→ retourne: { videoPath: '/tmp/xxx.mp4' }
   │
   ├─→ 2. ffmpeg.service.js
   │      └─→ extrait audio: videoPath → audioPath (.wav)
   │
   ├─→ 3. gemini.service.js
   │      └─→ analyse audio: audioPath → structured JSON
   │           ├── Transcription implicite
   │           └── Extraction recette
   │
   └─→ 4. cleanup.service.js
          └─→ supprime: videoPath + audioPath
```

---

# 5. Structure de projet attendue

```
backend/
 ├── src/
 │    ├── adapters/
 │    │     ├── videoDownloader/        ← EXISTANT
 │    │     │    ├── index.js
 │    │     │    ├── youtube.js
 │    │     │    └── tiktok.js
 │    │     └── (pas d'autre adapter nécessaire)
 │    │
 │    ├── services/
 │    │     ├── analyzeVideo.service.js    ← À CRÉER (orchestrateur principal)
 │    │     ├── ffmpeg.service.js          ← À CRÉER (extraction audio)
 │    │     ├── gemini.service.js          ← À CRÉER (multimodal analysis)
 │    │     └── cleanup.service.js         ← À CRÉER (suppression fichiers)
 │    │
 │    ├── controllers/
 │    │     └── video.controller.js        ← À CRÉER
 │    │
 │    ├── routes/
 │    │     └── video.routes.js            ← À CRÉER
 │    │
 │    ├── utils/
 │    │     └── validator.js               ← À CRÉER (validation JSON)
 │    │
 │    └── app.js                           ← À CRÉER (Fastify setup)
 │
 ├── tests/
 │    ├── unit/
 │    │    ├── ffmpeg.service.test.js
 │    │    ├── gemini.service.test.js
 │    │    └── cleanup.service.test.js
 │    └── integration/
 │         └── analyzeVideo.test.js
 │
 ├── tmp/                                  ← Fichiers temporaires (auto-nettoyés)
 ├── .env
 ├── .env.example
 ├── package.json
 └── README.md
```

---

# 6. API publique

## POST /api/v1/analyze-video

### Request

```json
{
  "video_url": "https://www.youtube.com/watch?v=xxxxx",
  "language": "fr"
}
```

**Validation :**
- `video_url` : string, requis, format URL valide (YouTube ou TikTok)
- `language` : enum ["fr", "en"], requis

### Response (succès - 200)

```json
{
  "success": true,
  "data": {
    "recipe_name": "Poulet rôti aux herbes",
    "ingredients": [
      { "name": "Poulet entier", "quantity": "1.5 kg" },
      { "name": "Thym", "quantity": "3 branches" },
      { "name": "Beurre", "quantity": "50g" }
    ],
    "steps": [
      "Préchauffer le four à 200°C",
      "Mélanger le beurre avec le thym haché",
      "Badigeonner le poulet avec le mélange",
      "Enfourner pendant 1h15"
    ],
    "calories": {
      "total": 2400,
      "per_serving": 600,
      "method": "estimated"
    },
    "similar_meals": [
      "Poulet basquaise",
      "Poulet au citron",
      "Poulet tikka masala"
    ]
  }
}
```

### Response (erreur - 400/500)

```json
{
  "success": false,
  "error": {
    "code": "INVALID_URL",
    "message": "URL de vidéo invalide ou non supportée"
  }
}
```

**Codes d'erreur possibles :**
- `INVALID_URL` : URL malformée ou plateforme non supportée
- `VIDEO_UNAVAILABLE` : Vidéo privée, supprimée ou géo-bloquée
- `DOWNLOAD_FAILED` : Échec du téléchargement
- `AUDIO_EXTRACTION_FAILED` : Erreur FFmpeg
- `GEMINI_FAILED` : Erreur d'analyse IA
- `INVALID_JSON` : Réponse Gemini non parsable
- `TIMEOUT` : Dépassement du timeout (120s)

---

# 7. Pipeline de traitement (ordre STRICT)

## Flux nominal

1. **Validation de l'URL**
   - Vérifier format URL
   - Détecter plateforme (YouTube/TikTok)
   - Rejeter si non supportée

2. **Téléchargement vidéo** (via `videoDownloader`)
   ```javascript
   const { videoPath } = await videoDownloader.download(video_url);
   // retourne: { videoPath: '/tmp/clip2cook_xxxxx.mp4' }
   ```

3. **Extraction audio** (FFmpeg)
   ```javascript
   const audioPath = await ffmpegService.extractAudio(videoPath);
   // retourne: '/tmp/clip2cook_xxxxx_audio.wav'
   ```

4. **Analyse multimodale** (Gemini)
   ```javascript
   const recipe = await geminiService.analyzeAudio(audioPath, language);
   // retourne: { recipe_name, ingredients, steps, calories, similar_meals }
   ```

5. **Validation du JSON**
   ```javascript
   const isValid = validator.validateRecipe(recipe);
   if (!isValid) throw new Error('INVALID_JSON');
   ```

6. **Nettoyage systématique**
   ```javascript
   await cleanup([videoPath, audioPath]);
   ```

## Gestion des erreurs

À chaque étape, en cas d'erreur :
1. Logger l'erreur avec contexte
2. Nettoyer les fichiers créés jusqu'ici
3. Retourner erreur HTTP appropriée

---

# 8. Services détaillés

## 8.1 analyzeVideo.service.js (ORCHESTRATEUR)

**Responsabilité :** Coordonner tout le pipeline

```javascript
// Pseudo-code
async function analyzeVideo(videoUrl, language) {
  let videoPath, audioPath;
  
  try {
    // 1. Télécharger vidéo
    const downloadResult = await videoDownloader.download(videoUrl);
    videoPath = downloadResult.videoPath;
    
    // 2. Extraire audio
    audioPath = await ffmpegService.extractAudio(videoPath);
    
    // 3. Analyser avec Gemini
    const recipe = await geminiService.analyzeAudio(audioPath, language);
    
    // 4. Valider le JSON
    if (!validator.validateRecipe(recipe)) {
      throw new Error('INVALID_JSON');
    }
    
    return recipe;
    
  } catch (error) {
    console.error('Pipeline failed:', error);
    throw error;
    
  } finally {
    // 5. Nettoyage TOUJOURS exécuté
    await cleanup.deleteFiles([videoPath, audioPath]);
  }
}
```

**Tests requis :**
- ✅ Téléchargement réussi → extraction → analyse → JSON valide
- ✅ Échec téléchargement → pas de fichiers résiduels
- ✅ Échec extraction → nettoyage vidéo téléchargée
- ✅ Timeout global respecté (120s)

---

## 8.2 ffmpeg.service.js (EXTRACTION AUDIO)

**Responsabilité :** Convertir vidéo en fichier audio WAV

```javascript
const ffmpeg = require('fluent-ffmpeg');
const ffmpegStatic = require('ffmpeg-static');
const path = require('path');
const { v4: uuidv4 } = require('uuid');

ffmpeg.setFfmpegPath(ffmpegStatic);

async function extractAudio(videoPath) {
  return new Promise((resolve, reject) => {
    const audioPath = path.join('/tmp', `clip2cook_${uuidv4()}_audio.wav`);
    
    ffmpeg(videoPath)
      .output(audioPath)
      .audioCodec('pcm_s16le')  // WAV format
      .audioChannels(1)          // Mono
      .audioFrequency(16000)     // 16kHz (optimal pour Gemini)
      .noVideo()
      .on('end', () => resolve(audioPath))
      .on('error', (err) => reject(new Error('AUDIO_EXTRACTION_FAILED')))
      .run();
  });
}

module.exports = { extractAudio };
```

**Spécifications audio :**
- Format : WAV (PCM 16-bit)
- Canaux : Mono (1 channel)
- Fréquence : 16 kHz
- Taille max : ~20 MB (limite Gemini)

**Tests requis :**
- ✅ Vidéo MP4 valide → WAV généré
- ✅ Vidéo corrompue → erreur explicite
- ✅ Chemin audio retourné existe réellement

---

## 8.3 gemini.service.js (ANALYSE MULTIMODALE)

**Responsabilité :** Transcrire audio + extraire recette en une passe

```javascript
const { GoogleGenerativeAI } = require("@google/generative-ai");
const fs = require('fs');

const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);

async function analyzeAudio(audioPath, language) {
  try {
    const model = genAI.getGenerativeModel({
      model: "gemini-1.5-flash",
      systemInstruction: buildSystemInstruction(language)
    });

    // Lire fichier audio et convertir en base64
    const audioData = fs.readFileSync(audioPath);
    const audioBase64 = audioData.toString('base64');

    const audioPart = {
      inlineData: {
        data: audioBase64,
        mimeType: "audio/wav"
      }
    };

    const prompt = buildUserPrompt(language);
    
    // Appel Gemini avec audio + prompt
    const result = await model.generateContent([prompt, audioPart]);
    const responseText = result.response.text();
    
    // Nettoyer la réponse (enlever markdown si présent)
    const cleanJSON = responseText
      .replace(/```json\n?/g, '')
      .replace(/```\n?/g, '')
      .trim();
    
    return JSON.parse(cleanJSON);
    
  } catch (error) {
    console.error('Gemini analysis failed:', error);
    throw new Error('GEMINI_FAILED');
  }
}

function buildSystemInstruction(language) {
  const lang = language === 'fr' ? 'français' : 'English';
  
  return `You are a strict cooking recipe extractor.
You will receive audio from a cooking video in ${lang}.

CRITICAL RULES:
1. Transcribe the audio accurately
2. Extract ONLY information explicitly mentioned in the audio
3. Do NOT invent, guess, or hallucinate ingredients or steps
4. If quantities are unclear or not mentioned, use "unknown"
5. Output STRICT JSON only, no explanations, no markdown
6. The JSON must be valid and parsable

You are NOT creative. You are a DATA EXTRACTOR.`;
}

function buildUserPrompt(language) {
  if (language === 'fr') {
    return `Analyse cet audio de vidéo de cuisine et extrais UNIQUEMENT les informations explicitement mentionnées :

1. **Nom de la recette** (si mentionné clairement)
2. **Ingrédients** : nom + quantité (SEULEMENT si explicitement dits dans l'audio)
3. **Étapes de préparation** : ordonnées, concises, basées sur ce qui est dit
4. **Calories estimées** : approximation UNIQUEMENT basée sur les ingrédients identifiés
5. **3 plats similaires** : suggestions de recettes du même type

RÈGLES STRICTES :
- Si une quantité n'est pas mentionnée → "unknown"
- Si un ingrédient est montré mais pas nommé → ne pas l'inclure
- Ne jamais inventer d'information

FORMAT DE SORTIE (JSON STRICT, SANS MARKDOWN) :
{
  "recipe_name": "string",
  "ingredients": [{"name": "string", "quantity": "string"}],
  "steps": ["string"],
  "calories": {
    "total": number,
    "per_serving": number,
    "method": "estimated"
  },
  "similar_meals": ["string"]
}`;
  }
  
  // Version anglaise
  return `Analyze this cooking video audio and extract ONLY information explicitly mentioned:

1. **Recipe name** (if clearly stated)
2. **Ingredients**: name + quantity (ONLY if explicitly said in the audio)
3. **Preparation steps**: ordered, concise, based on what is said
4. **Estimated calories**: rough estimation ONLY based on identified ingredients
5. **3 similar meals**: suggestions of similar recipes

STRICT RULES:
- If a quantity is not mentioned → "unknown"
- If an ingredient is shown but not named → do not include it
- Never invent information

OUTPUT FORMAT (STRICT JSON, NO MARKDOWN):
{
  "recipe_name": "string",
  "ingredients": [{"name": "string", "quantity": "string"}],
  "steps": ["string"],
  "calories": {
    "total": number,
    "per_serving": number,
    "method": "estimated"
  },
  "similar_meals": ["string"]
}`;
}

module.exports = { analyzeAudio };
```

**Limites Gemini à respecter :**
- Taille audio max : 20 MB
- Formats supportés : WAV, MP3, FLAC, AAC
- Timeout : 60s par requête
- Rate limit gratuit : 15 req/min, 1500 req/jour

**Tests requis :**
- ✅ Audio français → JSON français valide
- ✅ Audio anglais → JSON anglais valide
- ✅ Audio avec bruit de fond → extraction partielle acceptable
- ✅ Audio vide/corrompu → erreur explicite
- ✅ Réponse Gemini invalide → erreur GEMINI_FAILED

---

## 8.4 cleanup.service.js (NETTOYAGE)

**Responsabilité :** Supprimer les fichiers temporaires de manière sûre

```javascript
const fs = require('fs').promises;
const path = require('path');

async function deleteFiles(filePaths) {
  const deletions = filePaths
    .filter(Boolean) // Ignore null/undefined
    .map(async (filePath) => {
      try {
        // Vérifier que le fichier est bien dans /tmp
        if (!filePath.startsWith('/tmp/')) {
          console.warn(`Skipping deletion of non-tmp file: ${filePath}`);
          return;
        }
        
        await fs.unlink(filePath);
        console.log(`Deleted: ${filePath}`);
      } catch (error) {
        // Ne pas planter si fichier déjà supprimé
        if (error.code !== 'ENOENT') {
          console.error(`Failed to delete ${filePath}:`, error);
        }
      }
    });
  
  await Promise.all(deletions);
}

module.exports = { deleteFiles };
```

**Règles de sécurité :**
- ✅ Accepter uniquement les chemins commençant par `/tmp/`
- ✅ Ne jamais planter si fichier déjà supprimé
- ✅ Logger les suppressions pour debug

**Tests requis :**
- ✅ Suppression fichier existant → succès
- ✅ Suppression fichier inexistant → pas d'erreur
- ✅ Tentative suppression hors /tmp → rejetée
- ✅ Tableau de chemins mixtes → traités correctement

---

## 8.5 validator.js (VALIDATION JSON)

**Responsabilité :** Valider la structure du JSON Gemini

```javascript
function validateRecipe(recipe) {
  if (!recipe || typeof recipe !== 'object') return false;
  
  // Champs obligatoires
  if (!recipe.recipe_name || typeof recipe.recipe_name !== 'string') return false;
  if (!Array.isArray(recipe.ingredients)) return false;
  if (!Array.isArray(recipe.steps)) return false;
  if (!Array.isArray(recipe.similar_meals)) return false;
  
  // Validation ingredients
  for (const ingredient of recipe.ingredients) {
    if (!ingredient.name || !ingredient.quantity) return false;
  }
  
  // Validation calories
  if (!recipe.calories || typeof recipe.calories !== 'object') return false;
  if (typeof recipe.calories.total !== 'number') return false;
  if (typeof recipe.calories.per_serving !== 'number') return false;
  if (recipe.calories.method !== 'estimated') return false;
  
  return true;
}

module.exports = { validateRecipe };
```

---

# 9. Configuration (.env)

```bash
# Gemini API
GEMINI_API_KEY=your_gemini_api_key_here

# Server
PORT=3000
NODE_ENV=development

# Timeouts (en millisecondes)
DOWNLOAD_TIMEOUT=60000
FFMPEG_TIMEOUT=30000
GEMINI_TIMEOUT=60000
GLOBAL_TIMEOUT=120000

# Limites
MAX_VIDEO_SIZE_MB=100
MAX_AUDIO_SIZE_MB=20
```

**Comment obtenir GEMINI_API_KEY (gratuit) :**
1. Aller sur https://aistudio.google.com/
2. Se connecter avec Google
3. Cliquer "Get API Key"
4. Copier la clé dans `.env`

---

# 10. Dépendances (package.json)

```json
{
  "name": "clip2cook-backend",
  "version": "1.0.0",
  "dependencies": {
    "fastify": "^4.25.0",
    "@fastify/cors": "^8.4.0",
    "@google/generative-ai": "^0.1.3",
    "fluent-ffmpeg": "^2.1.2",
    "ffmpeg-static": "^5.2.0",
    "uuid": "^9.0.1",
    "dotenv": "^16.3.1"
  },
  "devDependencies": {
    "jest": "^29.7.0",
    "supertest": "^6.3.3"
  }
}
```

---

# 11. Tests obligatoires

## 11.1 Tests unitaires

### ffmpeg.service.test.js
```javascript
describe('FFmpeg Service', () => {
  it('should extract audio from valid video', async () => {
    const audioPath = await extractAudio('test/fixtures/sample.mp4');
    expect(fs.existsSync(audioPath)).toBe(true);
    expect(path.extname(audioPath)).toBe('.wav');
  });
  
  it('should reject corrupted video', async () => {
    await expect(extractAudio('test/fixtures/corrupted.mp4'))
      .rejects.toThrow('AUDIO_EXTRACTION_FAILED');
  });
});
```

### gemini.service.test.js
```javascript
describe('Gemini Service', () => {
  it('should parse valid audio and return JSON', async () => {
    const result = await analyzeAudio('test/fixtures/sample_audio.wav', 'fr');
    expect(result).toHaveProperty('recipe_name');
    expect(result.ingredients).toBeInstanceOf(Array);
  });
  
  it('should handle Gemini API errors', async () => {
    // Mock Gemini failure
    await expect(analyzeAudio('invalid', 'fr'))
      .rejects.toThrow('GEMINI_FAILED');
  });
});
```

## 11.2 Tests d'intégration

### analyzeVideo.test.js
```javascript
describe('Full Pipeline', () => {
  it('should process valid YouTube URL end-to-end', async () => {
    const result = await analyzeVideo(
      'https://youtube.com/watch?v=test',
      'fr'
    );
    
    expect(result.recipe_name).toBeTruthy();
    expect(result.ingredients.length).toBeGreaterThan(0);
    
    // Vérifier nettoyage
    // (implémenter vérification qu'aucun fichier /tmp ne reste)
  });
});
```

---

# 12. Métriques de succès (Definition of Done)

✅ **Fonctionnel :**
- Pipeline complet fonctionne sur YouTube + TikTok
- JSON valide dans 100% des cas de succès
- Erreurs gérées proprement avec codes explicites

✅ **Performance :**
- Temps moyen < 60s (du POST au JSON final)
- Aucun fichier temporaire persistant après 2 minutes
- Rate limit Gemini respecté

✅ **Qualité code :**
- Couverture tests > 80%
- Tous les services isolés et testables
- Logs structurés pour debug

✅ **Sécurité :**
- Pas de clé API en dur
- Validation stricte des URLs
- Nettoyage garanti même en cas d'erreur

---

# 13. Limites connues et acceptées

⚠️ **Limites du MVP :**
- Vidéos max 10 minutes (limite pratique)
- Langues supportées : FR + EN uniquement
- Pas de détection visuelle (audio uniquement)
- Précision calories : estimation approximative
- Pas d'historique ni de cache

⚠️ **Dépendances externes :**
- Gemini API (gratuit mais rate limited)
- Disponibilité YouTube/TikTok
- Qualité audio de la vidéo source

---

# 14. Checklist développement

## Phase 1 : Setup (1h)
- [ ] Créer structure dossiers
- [ ] Installer dépendances
- [ ] Configurer `.env`
- [ ] Tester Gemini API avec exemple simple

## Phase 2 : Services (3-4h)
- [ ] Implémenter `ffmpeg.service.js`
- [ ] Implémenter `gemini.service.js`
- [ ] Implémenter `cleanup.service.js`
- [ ] Implémenter `validator.js`
- [ ] Tests unitaires de chaque service

## Phase 3 : Orchestration (2h)
- [ ] Implémenter `analyzeVideo.service.js`
- [ ] Intégrer avec `videoDownloader` existant
- [ ] Tests d'intégration

## Phase 4 : API (1h)
- [ ] Créer controller + routes Fastify
- [ ] Gestion erreurs HTTP
- [ ] CORS configuration

## Phase 5 : Tests & Validation (1-2h)
- [ ] Tests end-to-end avec vraies vidéos
- [ ] Vérifier nettoyage fichiers
- [ ] Load testing (rate limits)

**Total estimé : 8-10 heures de dev**

---

# 15. Règle d'or finale

> **Le backend ne comprend pas la vidéo. Il transforme un signal audio brut en données structurées, sans jamais inventer d'information.**

---

🚀 **Ce document est prêt pour implémentation immédiate. Tous les services sont détaillés, testables, et s'intègrent avec ton module `videoDownloader` existant.**