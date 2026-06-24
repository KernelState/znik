const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("znik", .{
        .root_source_file = b.path("src/znik.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    mod.linkSystemLibrary("PoenCl", .{ .needed = true });

    const lib = b.addLibrary(.{
        .name = "znik",
        .root_module = mod,
    });

    b.installArtifact(lib);


    const mod_tests = b.addTest(.{
        .root_module = mod,
    });

    const run_mod_tests = b.addRunArtifact(mod_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);

    const exe = b.addExecutable(.{
        .name = "znik_example",
        .root_module = b.addModule("example", .{
            .root_source_file = b.path("src/example.zig"),
            .optimize = optimize,
            .target = target,
        }),
    });
    const install_ex = b.addInstallArtifact(exe, .{});
    const run_ex = b.addRunArtifact(exe);
    const example_run = b.step("example", "Run the example code");
    example_run.dependOn(&install_ex.step);
    example_run.dependOn(&run_ex.step);
}
