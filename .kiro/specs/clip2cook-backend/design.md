# Design Document: Clip2Cook Backend

## Overview

Clip2Cook Backend is a Node.js service that transforms cooking videos from YouTube and TikTok into structured recipe JSON data. The system follows a stateless, pipeline-based architecture using existing videoDownloader module, FFmpeg for audio extraction, and Gemini 1.5 Flash for multimodal analysis.

The core design principle is **fail-fast with guaranteed cleanup** - any error at any stage triggers immediate cleanup of temporary files, ensuring the system remains stateless and resource-efficient.

## Architecture

### High-Level Architecture

```mermaid
graph TD
    A[Client Request] --> B[Fastify API Server]
    B --> C[Video Controller]
    C --> D[Analyze Video Service - Orchestrator]
    
    D --> E[VideoDownloader Module]
    E --> F[FFmpeg Service]
    F --> G[Gemini Service]
    G --> H[Validator Service]
    H --> I[Cleanup Service]
    
    D --> I
    I --> J[JSON Response]
    J --> B
    B --> A
    
    K[/tmp Directory] --> E
    K --> F
    F --> K
    I --> K
```

### Service Layer Architecture

The system is organized into distinct service layers:

1. **API Layer**: Fastify server with routes and controllers
2. **Orchestration Layer**: Main business logic coordinator
3. **Processing Services**: Specialized services for each processing step
4. **Utility Layer**: Validation and cleanup utilities
5. **External Integrations**: VideoDownloader module and Gemini API

### Data Flow

```mermaid
sequenceDiagram
    participant C as Client
    participant API as Fastify API
    participant O as Orchestrator
    participant VD as VideoDownloader
    participant FF as FFmpeg Service
    participant G as Gemini Service
    participant V as Validator
    participant CL as Cleanup
    
    C->>API: POST /api/v1/analyze-video
    API->>O: analyzeVideo(url, language)
    
    O->>VD: download(videoUrl)
    VD-->>O: videoPath
    
    O->>FF: extractAudio(videoPath)
    FF-->>O: audioPath
    
    O->>G: analyzeAudio(audioPath, language)
    G-->>O: recipeData
    
    O->>V: validateRecipe(recipeData)
    V-->>O: isValid
    
    O->>CL: deleteFiles([videoPath, audioPath])
    CL-->>O: cleanup complete
    
    O-->>API: recipeJSON
    API-->>C: HTTP 200 + JSON
```

## Components and Interfaces

### 1. API Layer

#### Video Controller (`src/controllers/video.controller.js`)

```javascript
interface VideoController {
  analyzeVideo(request: FastifyRequest, reply: FastifyReply): Promise<void>
}

interface AnalyzeVideoRequest {
  body: {
    video_url: string;
    language: 'fr' | 'en';
  }
}

interface AnalyzeVideoResponse {
  success: boolean;
  data?: RecipeData;
  error?: ErrorDetails;
}
```

#### Video Routes (`src/routes/video.routes.js`)

```javascript
interface VideoRoutes {
  registerRoutes(fastify: FastifyInstance): Promise<void>
}
```

### 2. Orchestration Layer

#### Analyze Video Service (`src/services/analyzeVideo.service.js`)

```javascript
interface AnalyzeVideoService {
  analyzeVideo(videoUrl: string, language: string): Promise<RecipeData>
}

interface ProcessingContext {
  videoPath?: string;
  audioPath?: string;
  startTime: number;
}
```

### 3. Processing Services

#### FFmpeg Service (`src/services/ffmpeg.service.js`)

```javascript
interface FFmpegService {
  extractAudio(videoPath: string): Promise<string>
}

interface AudioConfig {
  codec: 'pcm_s16le';
  channels: 1;
  frequency: 16000;
  format: 'wav';
}
```

#### Gemini Service (`src/services/gemini.service.js`)

```javascript
interface GeminiService {
  analyzeAudio(audioPath: string, language: string): Promise<RecipeData>
}

interface GeminiConfig {
  model: 'gemini-1.5-flash';
  maxFileSize: 20971520; // 20MB
  timeout: 60000; // 60s
}
```

#### Cleanup Service (`src/services/cleanup.service.js`)

```javascript
interface CleanupService {
  deleteFiles(filePaths: string[]): Promise<void>
}
```

### 4. Utility Layer

#### Validator (`src/utils/validator.js`)

```javascript
interface Validator {
  validateRecipe(recipe: any): boolean;
  validateUrl(url: string): boolean;
  validateLanguage(language: string): boolean;
}
```

### 5. External Integrations

#### VideoDownloader Module (Existing)

```javascript
interface VideoDownloader {
  downloadVideo(url: string, outputPath: string, options?: DownloadOptions): Promise<string>
}

interface DownloadOptions {
  audioOnly?: boolean;
}
```

## Data Models

### Recipe Data Structure

```javascript
interface RecipeData {
  recipe_name: string;
  ingredients: Ingredient[];
  steps: string[];
  calories: CalorieInfo;
  similar_meals: string[];
}

interface Ingredient {
  name: string;
  quantity: string; // "unknown" if not specified
}

interface CalorieInfo {
  total: number;
  per_serving: number;
  method: 'estimated';
}
```

### Error Response Structure

```javascript
interface ErrorResponse {
  success: false;
  error: {
    code: ErrorCode;
    message: string;
  }
}

type ErrorCode = 
  | 'INVALID_URL'
  | 'VIDEO_UNAVAILABLE'
  | 'DOWNLOAD_FAILED'
  | 'AUDIO_EXTRACTION_FAILED'
  | 'GEMINI_FAILED'
  | 'INVALID_JSON'
  | 'TIMEOUT';
```

### Configuration Structure

```javascript
interface Config {
  gemini: {
    apiKey: string;
    timeout: number;
  };
  server: {
    port: number;
    environment: string;
  };
  timeouts: {
    download: number;
    ffmpeg: number;
    gemini: number;
    global: number;
  };
  limits: {
    maxVideoSizeMB: number;
    maxAudioSizeMB: number;
  };
}
```

## Implementation Details

### File Naming Strategy

All temporary files use UUID-based naming to prevent conflicts:

```javascript
const videoPath = `/tmp/clip2cook_${uuidv4()}.mp4`;
const audioPath = `/tmp/clip2cook_${uuidv4()}_audio.wav`;
```

### Error Handling Strategy

The system implements a **fail-fast with cleanup** strategy:

1. **Immediate Error Propagation**: Errors are caught and re-thrown with specific error codes
2. **Guaranteed Cleanup**: `finally` blocks ensure cleanup runs regardless of success/failure
3. **Context Preservation**: Processing context tracks created files for cleanup
4. **Timeout Management**: Global timeout prevents indefinite hanging

### Gemini Integration Strategy

#### System Instruction Design

The Gemini service uses carefully crafted system instructions to ensure:
- Strict JSON output without markdown formatting
- No hallucination of ingredients or steps
- Language-specific processing
- Consistent data structure

#### Audio Processing Optimization

- Audio is converted to optimal format for Gemini (16kHz mono WAV)
- File size is validated before sending to Gemini
- Base64 encoding is used for API transmission

### Security Considerations

1. **Path Validation**: Only files in `/tmp` directory can be deleted
2. **URL Validation**: Strict validation of YouTube/TikTok URLs
3. **Input Sanitization**: All user inputs are validated before processing
4. **API Key Protection**: Gemini API key loaded from environment variables
5. **Resource Limits**: File size and timeout limits prevent resource exhaustion

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Video Download Platform Detection
*For any* valid YouTube or TikTok URL, the system should correctly identify the platform and use the appropriate VideoDownloader method to produce a video file in /tmp
**Validates: Requirements 1.1, 1.2**

### Property 2: Invalid URL Error Handling
*For any* invalid or malformed URL, the system should return an error with code "INVALID_URL" without creating any temporary files
**Validates: Requirements 1.3**

### Property 3: Unique Filename Generation
*For any* concurrent processing requests, the system should generate unique filenames for both video and audio files to prevent conflicts
**Validates: Requirements 1.5, 2.5**

### Property 4: Audio Extraction Format Consistency
*For any* valid video file, the FFmpeg service should extract audio in WAV format with mono channel at 16kHz frequency, and the output file should be under 20MB
**Validates: Requirements 2.1, 2.2, 2.4**

### Property 5: Audio Extraction Error Handling
*For any* corrupted or invalid video file, the FFmpeg service should return an error with code "AUDIO_EXTRACTION_FAILED"
**Validates: Requirements 2.3**

### Property 6: Gemini Service Response Structure
*For any* valid audio file, the Gemini service should return structured JSON containing recipe_name, ingredients array, steps array, calories object, and similar_meals array
**Validates: Requirements 3.1, 3.2**

### Property 7: Language-Specific Processing
*For any* audio content, when language parameter is "fr" or "en", the Gemini service should process and respond in the corresponding language
**Validates: Requirements 3.3, 3.4**

### Property 8: Gemini Service Error Handling
*For any* Gemini API failure or invalid response, the system should return an error with code "GEMINI_FAILED"
**Validates: Requirements 3.5**

### Property 9: Recipe JSON Validation Completeness
*For any* recipe JSON object, the validator should verify all required fields (recipe_name, ingredients with name/quantity, steps as non-empty strings, calories with total/per_serving/method) are present and correctly formatted
**Validates: Requirements 4.1, 4.2, 4.3, 4.4**

### Property 10: JSON Validation Error Handling
*For any* invalid or incomplete JSON structure, the validator should return an error with code "INVALID_JSON"
**Validates: Requirements 4.5**

### Property 11: Guaranteed File Cleanup
*For any* processing request (successful or failed), the cleanup service should delete all temporary files created during processing, and should only delete files located in /tmp directory
**Validates: Requirements 5.1, 5.2, 5.3**

### Property 12: Cleanup Error Resilience
*For any* file deletion failure during cleanup, the system should log the error but continue operation without failing the overall request
**Validates: Requirements 5.4**

### Property 13: API Response Format Consistency
*For any* processing request, the system should return HTTP 200 with success:true for successful operations, or appropriate HTTP error codes (400/500) with standardized error format for failures
**Validates: Requirements 6.2, 6.3**

### Property 14: Input Validation Completeness
*For any* API request, the system should validate that video_url is a properly formatted YouTube/TikTok URL and language is either "fr" or "en"
**Validates: Requirements 6.4, 6.5**

### Property 15: Pipeline Execution Order
*For any* video analysis request, the orchestrator should execute steps in strict order (download, extract audio, analyze, validate, cleanup) and trigger cleanup immediately when any step fails
**Validates: Requirements 7.1, 7.2**

### Property 16: Timeout Management
*For any* processing request exceeding 120 seconds, the system should terminate the operation and return an error with code "TIMEOUT"
**Validates: Requirements 7.3, 7.4**

### Property 17: Comprehensive Logging
*For any* operation (successful or failed), the system should log each step execution with appropriate context, including error details for failures
**Validates: Requirements 7.5, 8.1, 8.5**

### Property 18: Standardized Error Response Format
*For any* error condition, the system should return a standardized error response with specific error codes and distinguish between client errors (400) and server errors (500)
**Validates: Requirements 8.2, 8.3**

### Property 19: Rate Limit Error Handling
*For any* rate limit exceeded scenario, the system should return appropriate error messages with clear indication of the rate limiting
**Validates: Requirements 8.4**

### Property 20: Configuration Loading and Validation
*For any* system startup, the system should load configuration from environment variables and enforce required configurations like GEMINI_API_KEY, with configurable timeouts and file size limits
**Validates: Requirements 9.1, 9.3, 9.4**

## Testing Strategy

### Unit Testing Approach

Each service is tested in isolation with mocked dependencies:

- **FFmpeg Service**: Test audio extraction with sample video files
- **Gemini Service**: Test with mock API responses and error scenarios
- **Cleanup Service**: Test file deletion with various path scenarios
- **Validator Service**: Test JSON validation with valid/invalid structures

### Integration Testing Approach

End-to-end pipeline testing with real but controlled inputs:

- **Complete Pipeline**: Test with sample YouTube/TikTok URLs
- **Error Scenarios**: Test failure at each pipeline stage
- **Cleanup Verification**: Ensure no temporary files remain after processing
- **Timeout Testing**: Verify timeout behavior under load

### Property-Based Testing Configuration

- **Framework**: Jest with fast-check for property-based testing
- **Iterations**: Minimum 100 iterations per property test
- **Test Tagging**: Each property test tagged with **Feature: clip2cook-backend, Property {number}: {property_text}**
- **Dual Testing**: Both unit tests (specific examples) and property tests (universal properties) for comprehensive coverage

### Test Configuration

- **Framework**: Jest with Supertest for API testing
- **Coverage Target**: Minimum 80% code coverage
- **Test Environment**: Isolated environment with test-specific configuration
- **Mock Strategy**: External APIs mocked, file system operations tested with temporary directories

## Performance Considerations

### Throughput Optimization

- **Concurrent Processing**: Multiple requests can be processed simultaneously
- **Resource Management**: FFmpeg processes are properly terminated
- **Memory Management**: Large files are streamed rather than loaded into memory

### Latency Optimization

- **Pipeline Efficiency**: Steps execute sequentially without unnecessary delays
- **Gemini Optimization**: Audio format optimized for fastest processing
- **Cleanup Efficiency**: Asynchronous file deletion doesn't block response

### Rate Limiting

- **Gemini Limits**: Respect 15 requests/minute, 1500 requests/day limits
- **Graceful Degradation**: Proper error messages when limits exceeded
- **Monitoring**: Log rate limit usage for capacity planning

## Deployment Considerations

### Environment Configuration

The system requires specific environment variables:
- `GEMINI_API_KEY`: Required for Gemini API access
- `PORT`: Server port (default: 3000)
- `NODE_ENV`: Environment mode (development/production)
- Timeout and limit configurations

### Resource Requirements

- **CPU**: FFmpeg processing requires moderate CPU resources
- **Memory**: Peak memory usage during video/audio processing
- **Storage**: Temporary storage in `/tmp` directory
- **Network**: Bandwidth for video downloads and Gemini API calls

### Monitoring and Logging

- **Structured Logging**: JSON-formatted logs for easy parsing
- **Error Tracking**: Comprehensive error logging with context
- **Performance Metrics**: Processing time and success rate tracking
- **Resource Monitoring**: File system usage and cleanup verification

## Error Handling

### Error Categories

1. **Client Errors (400)**: Invalid URLs, unsupported formats, validation failures
2. **Server Errors (500)**: Service failures, API errors, timeout exceeded
3. **Rate Limit Errors (429)**: Gemini API rate limits exceeded

### Recovery Strategies

- **Retry Logic**: Transient failures can be retried with exponential backoff
- **Graceful Degradation**: Partial results when possible
- **Circuit Breaker**: Prevent cascade failures from external services

### Cleanup Guarantees

The system guarantees cleanup in all scenarios:
- **Success Path**: Normal cleanup after successful processing
- **Error Path**: Cleanup triggered by error handlers
- **Timeout Path**: Cleanup triggered by timeout handlers
- **Process Termination**: OS-level cleanup of `/tmp` files