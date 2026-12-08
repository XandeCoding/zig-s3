const std = @import("std");
const Uri = std.Uri;
const client_impl = @import("../client/implementation.zig");
const xml = @import("../common/xml.zig");
const S3Client = client_impl.S3Client;
const errors = @import("../common/errors.zig");
const S3Error = errors.S3Error;

pub const CreateMultipartUploadOptions = struct {};

pub fn createMultipartUpload(
    self: *S3Client,
    bucket_name: []const u8,
    key: []const u8,
    _: CreateMultipartUploadOptions,
) ![]const u8 {
    const uri = try std.fmt.allocPrint(
        self.allocator,
        "{s}/{s}/{s}?uploads=",
        .{ self.config.endpoint, bucket_name, key },
    );
    defer self.allocator.free(uri);
    // TODO: MEDIR TAMANHO DO PAYLOAD
    var buffer: [4096]u8 = undefined;
    var out: std.Io.Writer = .fixed(&buffer);

    const req = try self.request(.{
        .method = .POST,
        .uri = try Uri.parse(uri),
        .response_body_writer = &out,
    });
    defer req.deinit(self.allocator);

    if (req.status != .ok) {
        return S3Error.InvalidResponse;
    }

    const data = out.buffered();
    const upload_id = try xml.getByKey(self.allocator, data, "UploadId");

    return upload_id;
}
