# Implementation Plan: Clip2Cook Backend

## Overview

This implementation plan converts the Clip2Cook backend design into a series of incremental coding tasks. Each task builds on previous ones, starting with project setup, then implementing core services, orchestration, API layer, and comprehensive testing. The implementation uses JavaScript/Node.js and integrates with the existing videoDownloader module.

## Tasks

- [x] 1. Project Setup and Configuration
  - Create backend directory structure following the design specification
  - Initialize package.json with required dependencies (Fastify, Gemini AI, FFmpeg, Jest, etc.)
  - Set up .env.example with all required environment variables
  - Create basic app.js with Fastify server setup
  - _Requirements: 9.1, 9.2_

- [x] 2. Implement Core Services Layer
  - [x] 2.1 Implement FFmpeg Service
    - Create src/services/ffmpeg.service.js with extractAudio function
    - Configure FFmpeg to output WAV format (mono, 16kHz)
    - Implement unique filename generation for audio files
    - Add error handling for corrupted video files
    - _Requirements: 2.1, 2.2, 2.3, 2.5_

  - [x] 2.2 Write property tests for FFmpeg Service
    - **Property 4: Audio Extraction Format Consistency**
    - **Property 5: Audio Extraction Error Handling**
    - **Validates: Requirements 2.1, 2.2, 2.3, 2.4**

  - [x] 2.3 Implement Gemini Service
    - Create src/services/gemini.service.js with analyzeAudio function
    - Configure Gemini 1.5 Flash model with system instructions
    - Implement language-specific prompt generation (French/English)
    - Add JSON parsing and error handling for API responses
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

  - [x] 2.4 Write property tests for Gemini Service
    - **Property 6: Gemini Service Response Structure**
    - **Property 7: Language-Specific Processing**
    - **Property 8: Gemini Service Error Handling**
    - **Validates: Requirements 3.1, 3.2, 3.3, 3.4, 3.5**

  - [x] 2.5 Implement Cleanup Service
    - Create src/services/cleanup.service.js with deleteFiles function
    - Add security validation to only delete files in /tmp directory
    - Implement error-resilient file deletion with proper logging
    - _Requirements: 5.1, 5.2, 5.3, 5.4_

  - [x] 2.6 Write property tests for Cleanup Service
    - **Property 11: Guaranteed File Cleanup**
    - **Property 12: Cleanup Error Resilience**
    - **Validates: Requirements 5.1, 5.2, 5.3, 5.4**

- [x] 3. Implement Validation and Utilities
  - [x] 3.1 Implement Validator Utility
    - Create src/utils/validator.js with recipe validation functions
    - Add URL validation for YouTube and TikTok formats
    - Add language parameter validation
    - Implement comprehensive JSON structure validation
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 6.4, 6.5_

  - [x] 3.2 Write property tests for Validator
    - **Property 9: Recipe JSON Validation Completeness**
    - **Property 10: JSON Validation Error Handling**
    - **Property 14: Input Validation Completeness**
    - **Validates: Requirements 4.1, 4.2, 4.3, 4.4, 4.5, 6.4, 6.5**

- [x] 4. Implement Pipeline Orchestration
  - [x] 4.1 Implement Analyze Video Service (Orchestrator)
    - Create src/services/analyzeVideo.service.js as main orchestrator
    - Integrate with existing videoDownloader module
    - Implement strict step execution order with error handling
    - Add global timeout management (120 seconds)
    - Ensure cleanup is called in all scenarios (success/failure/timeout)
    - _Requirements: 1.1, 1.2, 1.3, 1.5, 7.1, 7.2, 7.3, 7.4_

  - [x] 4.2 Write property tests for Pipeline Orchestration
    - **Property 1: Video Download Platform Detection**
    - **Property 2: Invalid URL Error Handling**
    - **Property 3: Unique Filename Generation**
    - **Property 15: Pipeline Execution Order**
    - **Property 16: Timeout Management**
    - **Validates: Requirements 1.1, 1.2, 1.3, 1.5, 7.1, 7.2, 7.3, 7.4**

- [-] 5. Checkpoint - Core Services Integration
  - Ensure all core services work together correctly
  - Test the complete pipeline with sample video files
  - Verify file cleanup works in all scenarios
  - Ask the user if questions arise

- [ ] 6. Implement API Layer
  - [ ] 6.1 Implement Video Controller
    - Create src/controllers/video.controller.js with analyzeVideo endpoint handler
    - Add request validation and error response formatting
    - Implement standardized success and error response structures
    - _Requirements: 6.1, 6.2, 6.3, 8.2, 8.3_

  - [ ] 6.2 Implement Video Routes
    - Create src/routes/video.routes.js with POST /api/v1/analyze-video route
    - Configure CORS support for cross-origin requests
    - Add route-level validation and error handling
    - _Requirements: 6.1, 6.6_

  - [ ] 6.3 Update Main Application
    - Update src/app.js to register video routes
    - Add global error handling middleware
    - Configure logging and monitoring
    - _Requirements: 7.5, 8.1, 8.5_

  - [ ] 6.4 Write integration tests for API Layer
    - **Property 13: API Response Format Consistency**
    - **Property 17: Comprehensive Logging**
    - **Property 18: Standardized Error Response Format**
    - **Property 19: Rate Limit Error Handling**
    - **Validates: Requirements 6.2, 6.3, 7.5, 8.1, 8.2, 8.3, 8.4, 8.5**

- [ ] 7. Configuration and Environment Setup
  - [ ] 7.1 Implement Configuration Management
    - Create configuration loading system from environment variables
    - Add validation for required configuration (GEMINI_API_KEY)
    - Implement configurable timeouts and file size limits
    - Add startup validation with clear error messages
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

  - [ ] 7.2 Write property tests for Configuration
    - **Property 20: Configuration Loading and Validation**
    - **Validates: Requirements 9.1, 9.3, 9.4**

- [ ] 8. Comprehensive Testing Suite
  - [ ] 8.1 Write unit tests for all services
    - Create test files for FFmpeg, Gemini, Cleanup, and Validator services
    - Test specific examples and edge cases
    - Mock external dependencies appropriately
    - _Requirements: 10.1, 10.3_

  - [ ] 8.2 Write integration tests for complete pipeline
    - Test end-to-end processing with sample YouTube/TikTok URLs
    - Test error scenarios at each pipeline stage
    - Verify cleanup behavior in all scenarios
    - Test timeout and rate limiting behavior
    - _Requirements: 10.2, 10.5_

  - [ ] 8.3 Set up test configuration and coverage
    - Configure Jest with proper test environment
    - Set up code coverage reporting (target: 80%)
    - Create test fixtures and sample data
    - _Requirements: 10.4_

- [ ] 9. Final Integration and Documentation
  - [ ] 9.1 Create project documentation
    - Update README.md with setup and usage instructions
    - Document API endpoints and response formats
    - Add troubleshooting guide and common issues
    - _Requirements: All requirements for user guidance_

  - [ ] 9.2 Final integration testing
    - Test complete system with real YouTube and TikTok videos
    - Verify all error scenarios work correctly
    - Test system under load and verify rate limiting
    - Ensure no temporary files persist after processing
    - _Requirements: All requirements for system validation_

- [ ] 10. Final Checkpoint - Production Readiness
  - Ensure all tests pass with minimum 80% coverage
  - Verify all environment variables are documented
  - Test deployment configuration
  - Ask the user if questions arise

## Notes

- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation and user feedback
- Property tests validate universal correctness properties across many inputs
- Unit tests validate specific examples and edge cases
- Integration tests verify end-to-end system behavior
- The implementation integrates with the existing videoDownloader module without modification
- All tasks are required for comprehensive implementation from the start