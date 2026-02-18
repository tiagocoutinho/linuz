# V4L2 zig library

Human friendly interface to the 
[video for linux](https://www.kernel.org/doc/html/latest/userspace-api/media/v4l/v4l2.html)
sub-system in zig.

This library is compatible with **zig 0.15.x**.

## Setup

To use this library on your zig project simply:

```bash
$ zig fetch --save="v4l2" git+https://codeberg.org/tiagocoutinho/v4l2.zig
```

Then, add to `build.zig`, after the executable definition:

```zig
const v4l2 = b.dependency("v4l2", .{.target = target, .optimize = optimize,});
exe.root_module.addImport("v4l2", v4l2.module("v4l2"));
```

## Basic usage

Here is a basic example to get you started:

```zig
const std = @import("std");
const v4l2 = @import("v4l2");      // Import the v4l2 module
const Device = v4l2.Device,        // Some helpers
const Capture = v4l2.Capture;

pub fn main() !void {
    const dev = try Device.fromId(0);          // Create the device
    defer dev.deinit();                        // Make sure to cleanup at the end
    const capture = Capture.init(dev);         // Get the video capture interface  
    try capture.setFormat(640, 480, .grey);    // Set the capture format
    try capture.setFPS(10);                    // Set the capture speed

    const stream = try capture.arm(2, .mmap);  // Arm the device. Get a reference to the stream 
    defer stream.deinit();                     // Make sure to cleanup at the end
    
    try stream.start();                        // Start the stream
    while (true) {
        var frame = try stream.next();               // Wait for a frame
        defer stream.free(&frame) catch {};          // Give back the frame when we're done with it
        std.debug.print("{f}\n", .{frame});          // Basic formatting
    }
}
```

## Video capture

### Static capture

By static we mean compile time known number of buffers

### Static memory map capture

```zig
fn acquire() !void {
    const dev = try Device.fromId(0)                 // Open a device
    defer dev.deinit();

    const capture = Capture.init(dev);               // Capture interface
    try capture.setFormat(1280, 960, .rgb24);        // Setup capture
    try capture.setFPS(30);

    const stream = try capture.arm(2, .mmap);        // Arm the camera in memory map mode
    defer stream.deinit();

    try stream.start();                              // Start the acquisition
    while (true) {
        var frame = try stream.next();               // Wait for a frame
        defer stream.free(&frame) catch {};          // Give back the frame when we're done with it
        std.debug.print("{f}\n", .{frame});          // Basic formatting
    }
}
```

The allocator free acquisition is possible because we use a compile time known
number of buffers (2 in the examples) and using memory map acquisition.

The call to `stream.next()` brings the last finished frame buffer from kernel
to user space so you have it reserved for you until you call `stream.free(frame)`.
This tells the kernel we don't need that buffer anymore so it can be reused to 
grab future frames.

### Static user memory capture

```zig
fn acquire() !void {
    const dev = try Device.fromId(0)                 // Open a device
    defer dev.deinit();

    const capture = Capture.init(dev);               // Capture interface
    try capture.setFormat(1280, 960, .rgb24);        // Setup capture
    try capture.setFPS(30);

    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const stream = try capture.arm(2, .{.userptr = allocator});
    defer stream.deinit();

    try stream.start();                              // Start the acquisition
    while (true) {
        var frame = try stream.next();               // Wait for a frame
        defer stream.free(&frame) catch {};          // Give back the frame when we're done with it
        std.debug.print("{f}\n", .{frame});          // Basic formatting
    }
}
```

In case of user memory acquisition, the allocator is needed to provide memory
for the image buffers (2 in the examples) so provide an adequate allocator is 
required.

### Dynamic memory map capture

```zig
fn acquire() !void {
    const dev = try Device.fromId(0)                 // Open a device
    defer dev.deinit();

    const capture = Capture.init(dev);               // Capture interface
    try capture.setFormat(1280, 960, .rgb24);        // Setup capture
    try capture.setFPS(30);

    var buffer: [256]u8 = undefined;
    var fba: std.heap.FixedBufferAllocator = .init(&buffer);
    const allocator = fba.allocator();

    // Arm the camera in memory map mode
    const stream = try capture.armDynamic(allocator, 2, .mmap);
    defer stream.deinit();

    try stream.start();                              // Start the acquisition
    while (true) {
        var frame = try stream.next();               // Wait for a frame
        defer stream.free(&frame) catch {};          // Give back the frame when we're done with it
        std.debug.print("{f}\n", .{frame});          // Basic formatting
    }
}
```

The allocator is needed to store a runtime known size array of buffers so a
fixed buffer allocator could be used in this case.

### Dynamic user memory capture

```zig
fn acquire() !void {
    const dev = try Device.fromId(0)                 // Open a device
    defer dev.deinit();

    const capture = Capture.init(dev);               // Capture interface
    try capture.setFormat(1280, 960, .rgb24);        // Setup capture
    try capture.setFPS(30);

    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();
    const stream = try capture.armDynamic(allocator, 2, .{.userptr = allocator});
    defer stream.deinit();

    try stream.start();                              // Start the acquisition
    while (true) {
        var frame = try stream.next();               // Wait for a frame
        defer stream.free(&frame) catch {};          // Give back the frame when we're done with it
        std.debug.print("{f}\n", .{frame});          // Basic formatting
    }
}
```

### Input selection

TODO

### Controls

TODO