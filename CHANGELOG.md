# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).


## [0.4.1] - 2026-12-25

### Fixed

- Created a new fingerprint to use in this fork

## [0.4.0] - 2026-12-15

### Added

- GitHub Actions CI pipeline (`pipeline.yaml`) with formatting checks, `zizmor` security checks, and automated unit + integration tests against RustFS

### Fixed

- HTTP request handling, `content_length` checks, encoding, formatting, and integration test stability across bucket and object operations

## [0.3.0] - 2026-11-01

### Added

- Multipart upload operations (`createMultipartUpload`, `putMultipartUpload`, `listMultipartUpload`, `completeMultipartUpload`, `abortMultipartUpload`)
- Automatic multipart chunking in `ObjectUploader`

### Changed

- Updated to Zig 0.17.0 (`std.Io`)
- Refactored bucket and object operations into dedicated modules
- Improved test performance and parallel builds

## [0.2.0] - 2024-03-XX

### Added

- File upload functionality with automatic binary conversion
- Integration tests for file operations
- Error handling for connection failures
- Documentation for test coverage
- Support for MinIO testing environment
- Bucket CRUD functionality completed

### Changed

- Updated to Zig 0.13.0 syntax
- Improved error handling in makeDir operations
- Reorganized test structure
- Cleaned up `build.zig.zon` paths

### Fixed

- Connection refused error handling
- Directory creation error handling
- Memory leaks in file operations
- Test cleanup procedures

## [0.1.0] - 2024-03-XX

### Added

- Initial S3 client implementation
- Basic bucket operations (create, delete, list)
- Basic object operations (put, get, delete)
- Basic error handling
- Initial documentation

[0.4.0]: https://github.com/XandeCoding/zig-s3/compare/0.3.0...0.4.0
[0.3.0]: https://github.com/XandeCoding/zig-s3/releases/tag/0.3.0
