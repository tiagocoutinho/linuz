const std = @import("std");

const Module = std.Build.Module;
const Import = Module.Import;
const Target = std.Build.ResolvedTarget;
const OptimizeMode = std.builtin.OptimizeMode;

fn get(b: *std.Build, name: []const u8, target: Target, optimize: OptimizeMode) *Module {
    const dep = b.dependency(name, .{
        .target = target,
        .optimize = optimize,
    });
    return dep.module(name);
}

fn lib(b: *std.Build, name: []const u8, target: Target, optimize: OptimizeMode) Module.Import {
    return .{
        .name = name,
        .module = get(b, name, target, optimize),
    };
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            lib(b, "v4l2", target, optimize),
            lib(b, "clap", target, optimize),
        },
    });
    const exe = b.addExecutable(.{
        .name = "v4l2_cli",
        .root_module = exe_mod,
    });
    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);
}
