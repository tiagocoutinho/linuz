const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const v4l2 = b.addExecutable(.{
        .name = "tc-v4l2",
        .root_source_file = b.path("src/v4l2.zig"),
        .target = target,
        .optimize = optimize,
    });
    v4l2.linkLibC();

    const raylib = b.addExecutable(.{
        .name = "tc-raylib",
        .root_source_file = b.path("src/raylib.zig"),
        .target = target,
        .optimize = optimize,
    });
    raylib.linkLibC();
    raylib.linkSystemLibrary("raylib");

    const fizzbuzz = b.addExecutable(.{
        .name = "tc-fizzbuzz",
        .root_source_file = b.path("src/fizzbuzz.zig"),
        .target = target,
        .optimize = optimize,
    });

    const advent2022 = b.addExecutable(.{
        .name = "advent2022",
        .root_source_file = b.path("src/advent2022.zig"),
        .target = target,
        .optimize = optimize,
    });

    b.installArtifact(v4l2);
    b.installArtifact(raylib);
    b.installArtifact(fizzbuzz);
    b.installArtifact(advent2022);

    const run_cmd = b.addRunArtifact(v4l2);

    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);
}
