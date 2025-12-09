const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const v4l2_module = b.addModule("v4l2", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    const lib = b.addLibrary(.{
        .name = "v4l2",
        .root_module = v4l2_module,
        .linkage = .static,
    });
    b.installArtifact(lib);

    const shared_lib = b.addLibrary(.{
        .name = "v4l2",
        .root_module = v4l2_module,
        .linkage = .dynamic,
    });
    b.installArtifact(shared_lib);
}
