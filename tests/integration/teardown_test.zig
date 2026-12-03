const std = @import("std");
const s3 = @import("s3");
const utils = @import("utils.zig");

test "teardown s3 tests" {
    const allocator = std.testing.allocator;
    const io = std.testing.io;

    const config = try utils.createS3ClientConfig();
    var client = try s3.S3Client.init(allocator, io, config);
    defer client.deinit();

    var threaded: std.Io.Threaded = .init(
        allocator,
        .{ .concurrent_limit = .unlimited },
    );
    defer threaded.deinit();
    var group: std.Io.Group = .init;
    const io_threaded = threaded.io();

    const buckets = try client.listBuckets(.{});
    defer allocator.free(buckets);

    for (buckets) |bucket| {
        const objects = try client.listObjects(bucket.name, .{});
        defer allocator.free(objects);

        for (objects) |object| {
            _ = group.concurrent(
                io_threaded,
                struct {
                    fn deleteObjectFn(
                        delete_allocator: std.mem.Allocator,
                        delete_client: *s3.S3Client,
                        delete_bucket_name: []const u8,
                        delete_object: s3.ObjectInfo,
                    ) !void {
                        _ = delete_client.deleteObject(
                            delete_bucket_name,
                            delete_object.key,
                            .{},
                        ) catch {};

                        delete_allocator.free(delete_object.key);
                        delete_allocator.free(delete_object.last_modified);
                        delete_allocator.free(delete_object.etag);
                    }
                }.deleteObjectFn,
                .{ allocator, &client, bucket.name, object },
            ) catch {};
        }

        // Delete all objects
        _ = group.await(io_threaded) catch {};
    }

    // Delete all buckets
    for (buckets) |bucket| {
        _ = group.concurrent(
            io_threaded,
            struct {
                fn deleteBucketFn(
                    delete_allocator: std.mem.Allocator,
                    delete_client: *s3.S3Client,
                    delete_bucket: s3.BucketInfo,
                ) !void {
                    _ = delete_client.deleteBucket(delete_bucket.name, .{}) catch {};
                    delete_allocator.free(delete_bucket.name);
                    delete_allocator.free(delete_bucket.creation_date);
                }
            }.deleteBucketFn,
            .{ allocator, &client, bucket },
        ) catch {};
    }

    _ = group.await(io_threaded) catch {};
}
