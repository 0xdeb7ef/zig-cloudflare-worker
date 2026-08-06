const std = @import("std");

pub fn build(b: *std.Build) void {
    const target: std.Build.ResolvedTarget = b.resolveTargetQuery(.{
        .cpu_arch = .wasm32,
        .os_tag = .freestanding,
        .abi = .none,
    });
    const optimize: std.builtin.OptimizeMode = .ReleaseSmall;

    const mod = b.addModule("worker", .{
        .root_source_file = b.path("zig/main.zig"),
        .target = target,
        .optimize = optimize,
    });

    const worker = b.addExecutable(.{
        .name = "worker",
        .root_module = mod,
    });
    worker.entry = .disabled;
    worker.rdynamic = true;
    worker.import_symbols = true;

    b.installArtifact(worker);

    // zls check
    const check = b.step("check", "Check if worker compiles");
    check.dependOn(&worker.step);
}
