# Requirements Document

## Introduction

Clip2Cook est un backend Node.js qui transforme des vidéos de cuisine publiques (YouTube/TikTok) en recettes structurées JSON. Le système utilise un module videoDownloader existant, FFmpeg pour l'extraction audio, et Gemini AI pour l'analyse multimodale (transcription + extraction de recette en une seule passe).

## Glossary

- **System**: Le backend Clip2Cook complet
- **VideoDownloader**: Module existant pour télécharger des vidéos YouTube/TikTok
- **FFmpeg_Service**: Service d'extraction audio utilisant FFmpeg
- **Gemini_Service**: Service d'analyse multimodale utilisant Gemini 1.5 Flash
- **Cleanup_Service**: Service de nettoyage des fichiers temporaires
- **Orchestrator**: Service principal coordonnant tout le pipeline
- **Recipe_JSON**: Structure JSON standardisée contenant la recette extraite
- **Temp_Files**: Fichiers temporaires créés dans /tmp pendant le traitement

## Requirements

### Requirement 1: Video Download Integration

**User Story:** As a developer, I want to integrate with the existing videoDownloader module, so that I can download videos from YouTube and TikTok without reimplementing download logic.

#### Acceptance Criteria

1. WHEN a valid YouTube URL is provided, THE System SHALL use the VideoDownloader to download the video to /tmp
2. WHEN a valid TikTok URL is provided, THE System SHALL use the VideoDownloader to download the video to /tmp
3. WHEN an invalid or unsupported URL is provided, THE System SHALL return an error with code "INVALID_URL"
4. WHEN a video is unavailable or private, THE System SHALL return an error with code "VIDEO_UNAVAILABLE"
5. THE System SHALL generate unique filenames for each download to prevent conflicts

### Requirement 2: Audio Extraction

**User Story:** As a system, I want to extract audio from downloaded videos, so that I can process the audio content for recipe analysis.

#### Acceptance Criteria

1. WHEN a video file is provided, THE FFmpeg_Service SHALL extract audio in WAV format
2. THE FFmpeg_Service SHALL configure audio as mono channel at 16kHz frequency
3. WHEN audio extraction fails, THE System SHALL return an error with code "AUDIO_EXTRACTION_FAILED"
4. THE FFmpeg_Service SHALL ensure extracted audio files are under 20MB (Gemini limit)
5. THE FFmpeg_Service SHALL generate unique audio filenames in /tmp directory

### Requirement 3: Multimodal Recipe Analysis

**User Story:** As a system, I want to analyze audio content using Gemini AI, so that I can extract structured recipe information from cooking videos.

#### Acceptance Criteria

1. WHEN audio content is provided, THE Gemini_Service SHALL transcribe and extract recipe information in one API call
2. THE Gemini_Service SHALL return structured JSON with recipe name, ingredients, steps, calories, and similar meals
3. WHEN the language parameter is "fr", THE Gemini_Service SHALL process content in French
4. WHEN the language parameter is "en", THE Gemini_Service SHALL process content in English
5. WHEN Gemini API fails or returns invalid data, THE System SHALL return an error with code "GEMINI_FAILED"
6. THE Gemini_Service SHALL respect rate limits (15 requests/minute, 1500/day)

### Requirement 4: JSON Validation

**User Story:** As a system, I want to validate extracted recipe data, so that I can ensure consistent and complete JSON responses.

#### Acceptance Criteria

1. WHEN recipe JSON is generated, THE System SHALL validate all required fields are present
2. THE System SHALL validate that ingredients array contains objects with "name" and "quantity" properties
3. THE System SHALL validate that steps array contains non-empty strings
4. THE System SHALL validate that calories object contains "total", "per_serving", and "method" properties
5. WHEN validation fails, THE System SHALL return an error with code "INVALID_JSON"

### Requirement 5: File Cleanup Management

**User Story:** As a system administrator, I want automatic cleanup of temporary files, so that the system remains stateless and doesn't accumulate storage.

#### Acceptance Criteria

1. WHEN processing completes successfully, THE Cleanup_Service SHALL delete all temporary video and audio files
2. WHEN processing fails at any stage, THE Cleanup_Service SHALL delete any files created up to that point
3. THE Cleanup_Service SHALL only delete files located in /tmp directory for security
4. WHEN a file deletion fails, THE System SHALL log the error but not fail the overall operation
5. THE System SHALL ensure no temporary files persist longer than 2 minutes after processing

### Requirement 6: API Endpoint Implementation

**User Story:** As a client application, I want a REST API endpoint to analyze videos, so that I can submit video URLs and receive structured recipe data.

#### Acceptance Criteria

1. WHEN a POST request is made to /api/v1/analyze-video, THE System SHALL accept video_url and language parameters
2. WHEN processing succeeds, THE System SHALL return HTTP 200 with success:true and recipe data
3. WHEN processing fails, THE System SHALL return appropriate HTTP error codes (400/500) with error details
4. THE System SHALL validate that video_url is a properly formatted URL for YouTube or TikTok
5. THE System SHALL validate that language is either "fr" or "en"
6. THE System SHALL implement CORS support for cross-origin requests

### Requirement 7: Pipeline Orchestration

**User Story:** As a system, I want coordinated execution of all processing steps, so that video analysis follows a reliable and error-resistant workflow.

#### Acceptance Criteria

1. THE Orchestrator SHALL execute steps in strict order: download, extract audio, analyze, validate, cleanup
2. WHEN any step fails, THE Orchestrator SHALL immediately trigger cleanup of created files
3. THE Orchestrator SHALL implement a global timeout of 120 seconds for the entire pipeline
4. WHEN timeout is exceeded, THE System SHALL return an error with code "TIMEOUT"
5. THE Orchestrator SHALL log each step execution with appropriate context for debugging

### Requirement 8: Error Handling and Logging

**User Story:** As a developer, I want comprehensive error handling and logging, so that I can debug issues and monitor system health.

#### Acceptance Criteria

1. WHEN any error occurs, THE System SHALL log the error with contextual information
2. THE System SHALL return standardized error responses with specific error codes
3. THE System SHALL distinguish between client errors (400) and server errors (500)
4. WHEN rate limits are exceeded, THE System SHALL return appropriate error messages
5. THE System SHALL log successful operations for monitoring and analytics

### Requirement 9: Configuration Management

**User Story:** As a system administrator, I want configurable system parameters, so that I can adjust timeouts, limits, and API keys without code changes.

#### Acceptance Criteria

1. THE System SHALL load configuration from environment variables
2. THE System SHALL require GEMINI_API_KEY for Gemini service authentication
3. THE System SHALL allow configuration of timeouts for download, FFmpeg, and Gemini operations
4. THE System SHALL allow configuration of maximum file sizes for videos and audio
5. WHEN required environment variables are missing, THE System SHALL fail to start with clear error messages

### Requirement 10: Testing Coverage

**User Story:** As a developer, I want comprehensive test coverage, so that I can ensure system reliability and catch regressions.

#### Acceptance Criteria

1. THE System SHALL include unit tests for each service (FFmpeg, Gemini, Cleanup, Validator)
2. THE System SHALL include integration tests for the complete pipeline
3. THE System SHALL test error scenarios and edge cases
4. THE System SHALL achieve minimum 80% code coverage
5. THE System SHALL include tests that verify file cleanup behavior