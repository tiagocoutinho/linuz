const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("v4l2", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .link_libc = true,
    });

    const exe = b.addExecutable(.{
        .name = "v4l2",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "v4l2", .module = mod },
            },
        }),
    });
    b.installArtifact(exe);
    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const rayapp = b.addExecutable(.{
        .name = "rayapp",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/raylib.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "v4l2", .module = mod },
            },
        }),
    });
    rayapp.linkSystemLibrary("raylib");
    b.installArtifact(rayapp);

    const ray_step = b.step("ray", "Run the raylib app");
    const ray_cmd = b.addRunArtifact(rayapp);
    ray_step.dependOn(&ray_cmd.step);
    ray_cmd.step.dependOn(b.getInstallStep());
    if (b.args) |args| {
        ray_cmd.addArgs(args);
    }
}
