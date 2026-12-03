const common_operations = @import("common_operations.zig");
const uploader_test = @import("uploader_test.zig");
const teardow_test = @import("teardown_test.zig");

test "integration tests" {
    _ = .{
        common_operations,
        uploader_test,
    };

    _ = teardow_test;
}
