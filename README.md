# zig-s3

[![Tests](https://img.shields.io/github/actions/workflow/status/XandeCoding/zig-s3/pipeline.yaml?branch=main&label=tests)](https://github.com/XandeCoding/zig-s3/actions/workflows/pipeline.yaml)
[![Zig](https://img.shields.io/badge/Zig-0.17.0+-f7a41d.svg?logo=zig&logoColor=white)](https://ziglang.org)
[![Release](https://img.shields.io/github/v/tag/XandeCoding/zig-s3?label=version)](https://github.com/XandeCoding/zig-s3/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Production-ready, zero-dependency S3 client library for Zig, supporting AWS S3 and S3-compatible object stores (MinIO, RustFS, Cloudflare R2, LocalStack, etc.) with AWS Signature V4 authentication.

## Features

- **Zero external dependencies** — built entirely on Zig's standard library (`0.17.0+`).
- **AWS Signature V4** — request signing for AWS S3 and custom S3-compatible endpoints.
- **Bucket & object lifecycle** — create, list, and delete buckets; put, get, list (with pagination and prefix filtering), and delete objects.
- **Multipart uploads** — low-level multipart upload control plus automatic multipart chunking for large files.
- **Content helpers** — `ObjectUploader` for one-call string, JSON, and file uploads with automatic abort on failure.

## Installation

Add `zig-s3` to your `build.zig.zon`:

```bash
zig fetch --save git+https://github.com/XandeCoding/zig-s3.git
```

Then import the `s3` module in your `build.zig`:

```zig
const zig_s3 = b.dependency("zig_s3", .{
    .target = target,
    .optimize = optimize,
});
exe.root_module.addImport("s3", zig_s3.module("s3"));
```

## Quick Start

```zig
const std = @import("std");
const s3 = @import("s3");

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;

    var client = try s3.S3Client.init(allocator, init.io, .{
        .access_key_id = "your-access-key",
        .secret_access_key = "your-secret-key",
        .region = "us-east-1", // optional, defaults to "us-east-1"
        // .endpoint = "http://localhost:9000", // optional, for S3-compatible services
    });
    defer client.deinit();

    try client.createBucket("my-bucket", .{});

    // Upload via helper (strings, JSON, or local files)
    var uploader = client.uploader(.{});
    try uploader.uploadString("my-bucket", "hello.txt", "Hello, S3!");
    try uploader.uploadJson("my-bucket", "meta.json", .{ .env = "prod", .ok = true });
    try uploader.uploadFile("my-bucket", "archive.tar.gz", "path/to/archive.tar.gz");

    // Download object (caller owns returned slice)
    const data = try client.getObject("my-bucket", "hello.txt", .{});
    defer allocator.free(data);
}
```

## API Overview

### Buckets

| Method | Signature | Description |
| ------ | --------- | ----------- |
| `createBucket` | `createBucket(bucket, .{ .object_lock = null }) !void` | Create a new bucket |
| `deleteBucket` | `deleteBucket(bucket, .{ .expected_bucket_owner = null }) !void` | Delete an empty bucket |
| `listBuckets` | `listBuckets(.{ .prefix = null, .max_buckets = null, .continuation_token = null }) ![]BucketInfo` | List buckets |

### Objects

| Method | Signature | Description |
| ------ | --------- | ----------- |
| `putObject` | `putObject(bucket, key, data, .{ .object_lock = null }) !void` | Upload an object |
| `getObject` | `getObject(bucket, key, .{}) ![]const u8` | Download an object |
| `deleteObject` | `deleteObject(bucket, key, .{}) !void` | Delete an object |
| `listObjects` | `listObjects(bucket, .{ .prefix = null, .max_keys = null, .start_after = null }) ![]ObjectInfo` | List objects (`ListObjectsV2`) |

### Multipart Uploads

| Method | Signature | Description |
| ------ | --------- | ----------- |
| `createMultipartUpload` | `createMultipartUpload(bucket, key, .{}) ![]const u8` | Initiate a multipart upload and return its `upload_id` |
| `putMultipartUpload` | `putMultipartUpload(bucket, key, upload_id, part_number, data, .{}) ![]const u8` | Upload a part and return its `ETag` |
| `listMultipartUpload` | `listMultipartUpload(bucket, key, upload_id, .{ .max_parts = 100 }) ![]const u8` | List uploaded parts |
| `completeMultipartUpload` | `completeMultipartUpload(bucket, key, upload_id, etags, .{}) !void` | Complete a multipart upload |
| `abortMultipartUpload` | `abortMultipartUpload(bucket, key, upload_id, .{}) !void` | Abort a multipart upload |

### `ObjectUploader`

Create with `client.uploader(.{ .upload_part_size_mb = 5, .minimum_multipart_upload_mb = 50 })`:

| Method | Signature | Description |
| ------ | --------- | ----------- |
| `uploadString` | `uploadString(bucket, key, content) !void` | Upload raw string content |
| `uploadJson` | `uploadJson(bucket, key, value) !void` | Serialize a Zig value to JSON and upload |
| `uploadFile` | `uploadFile(bucket, key, file_path) !void` | Upload a local file (uses `putObject` below threshold and multipart upload at or above `minimum_multipart_upload_mb`) |

> **Memory & Errors:** Returned slices from `getObject`, `createMultipartUpload`, `putMultipartUpload`, and `listMultipartUpload` are allocated on the client allocator and must be freed by the caller with `allocator.free(...)`. Items in `[]BucketInfo` and `[]ObjectInfo` provide `.deinit(allocator)`. Operations return typed errors from `s3.S3Error` (`InvalidCredentials`, `AccessDenied`, `BucketNotFound`, `BucketAlreadyExists`, `ObjectNotFound`, `ConnectionFailed`, `InvalidResponse`, etc.).

## Testing

Run unit tests:

```bash
zig build unit-test
```

Run integration tests (requires an S3-compatible server such as RustFS on port `9000`):

```bash
docker run -d \
  --name rustfs-server \
  -p 9000:9000 \
  -e RUSTFS_ACCESS_KEY=admin \
  -e RUSTFS_SECRET_KEY=admin123 \
  rustfs/rustfs:latest

zig build integration-test
```

Or run both unit and integration tests together:

```bash
zig build test
```

See [tests/integration/README.md](tests/integration/README.md) for more details on integration tests.

## License

[MIT](LICENSE) — originally forked from [algoflows/zig-s3](https://github.com/algoflows/zig-s3).
