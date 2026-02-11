const std = @import("std");

const Build = std.Build;
const Compile = Build.Step.Compile;
const Module = Build.Module;
const Import = Module.Import;
const Target = std.Build.ResolvedTarget;
const OptimizeMode = std.builtin.OptimizeMode;

fn lib(b: *Build, name: []const u8, target: Target, optimize: OptimizeMode) Import {
    const dep = b.dependency(name, .{
        .target = target,
        .optimize = optimize,
    });
    return .{
        .name = name,
        .module = dep.module(name),
    };
}

fn run(b: *Build, exe: *Compile) void {
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const raylib_dep = b.dependency("raylib", .{
        .target = target,
        .optimize = optimize,
    });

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
        .name = "v4l2_raylib",
        .root_module = exe_mod,
    });
    exe.linkLibrary(raylib_dep.artifact("raylib"));
    b.installArtifact(exe);

    run(b, exe);
}
