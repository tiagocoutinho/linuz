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
        var frame = try stream.next();         // Wait for a frame
        defer stream.free(&frame) catch {};    // Give back the frame when we're done with it
        std.debug.print("{f}\n", .{frame});    // Basic formatting
    }
}
```

## Video capture

Video capture can be made by creating a `Capture` object and setting
up the acquisition parameters like this:

```zig
const dev = try Device.fromId(0)           // Open a device
defer dev.deinit();

const capture = Capture.init(dev);         // Capture interface
try capture.setFormat(1280, 960, .rgb24);  // Setup capture
try capture.setFPS(30);
```

### Static memory map capture

By static we mean compile time known number of buffers.

```zig
const stream = try capture.arm(2, .mmap);  // Arm the camera in memory map mode
defer stream.deinit();

try stream.start();                        // Start the acquisition
while (true) {
    var frame = try stream.next();         // Wait for a frame
    defer stream.free(&frame) catch {};    // Give back the frame when we're done with it
    std.debug.print("{f}\n", .{frame});    // Basic formatting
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
var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
defer _ = gpa.deinit();
const allocator = gpa.allocator();

// Arm the camera in user ptr mode. Make sure to pass
// an allocator able to reserve enough memory to store
// at least N images 
const stream = try capture.arm(2, .{.userptr = allocator});
defer stream.deinit();

try stream.start();                              // Start the acquisition
while (true) {
    var frame = try stream.next();               // Wait for a frame
    defer stream.free(&frame) catch {};          // Give back the frame when we're done with it
    std.debug.print("{f}\n", .{frame});          // Basic formatting
}
```

In case of user memory acquisition, the allocator is needed to provide memory
for the image buffers (2 in the examples) so provide an adequate allocator is 
required.

### Dynamic memory map capture

```zig
var buffer: [256]u8 = undefined;
var fba: std.heap.FixedBufferAllocator = .init(&buffer);
const allocator = fba.allocator();

// Arm the camera in memory map mode
// The number of buffers could be something dynamic 
// (ex.: passed as function argument)
const stream = try capture.armDynamic(allocator, 2, .mmap);
defer stream.deinit();

try stream.start();                              // Start the acquisition
while (true) {
    var frame = try stream.next();               // Wait for a frame
    defer stream.free(&frame) catch {};          // Give back the frame when we're done with it
    std.debug.print("{f}\n", .{frame});          // Basic formatting
}
```

The allocator is needed to store a runtime known size array of buffers so a
fixed buffer allocator could be used in this case.

### Dynamic user memory capture

```zig
var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
defer _ = gpa.deinit();
const allocator = gpa.allocator();

// Arm the camera in user ptr mode. Make sure to pass
// an allocator able to reserve enough memory to store
// at least N images
// The number of buffers could be something dynamic 
// (ex.: passed as function argument)
const stream = try capture.armDynamic(allocator, 2, .{.userptr = allocator});
defer stream.deinit();

try stream.start();                              // Start the acquisition
while (true) {
    var frame = try stream.next();               // Wait for a frame
    defer stream.free(&frame) catch {};          // Give back the frame when we're done with it
    std.debug.print("{f}\n", .{frame});          // Basic formatting
}
```

### Inputs

*Get active input index and input information:*

```zig
const index: u32 = try dev.getInput();
const input: v4l2.Input = try dev.getInputInfo(index);
std.debug("Active input: {f}\n", .{input});
```

Set the active input:

```zig
try dev.setInput(0);
```

*Iterate over all supported inputs:*

```zig
var inputs = dev.iterInputs();
while (try inputs.next()) |input| {
    std.debug.print("{f}\n", .{input});
}
```

### Controls

*List controls:*

```zig
const controls = v4l2.Controls.init(dev);
var it = controls.iterator();

std.debug.print("Controls:\n", .{});
while (try it.next()) |control| {
    std.debug.print("  {f}", .{control});
    if (control.type == .menu) {
        std.debug.print("    menu=[", .{});
        var options = dev.iterMenu(control.id);
        while (try options.next()) |option| {
            print("\"{s}\", ", .{option.m.name});
        }
        std.debug.print("]", .{});
    }
    std.debug.print("\n", .{});
}
```

*Get control by name:*

```zig
const controls = v4l2.Controls.init(dev);

if (controls.getControlByName("Brightness")) |brightness| {
    std.debug.print("{f}\n", .{brightness});
} else {
    std.debug.print("Could not find brightness\n", .{});
}
```

*Get control value:*

```zig
const controls = v4l2.Controls.init(dev);

const brightness = controls.getControlByName("Brightness");
if (brightness) |ctrl| {
    if (v4l2.Controls.canGetValue(ctrl)) {
        const value = try controls.getValue(ctrl.id);
        std.debug.print("Brightness = {}\n", .{value});
    } else {
        std.debug.print("Cannot get brightness\n", .{});
    }
} else {
    std.debug.print("Could not find brightness\n", .{});
}
```

*Set control value:*

```zig
const controls = v4l2.Controls.init(dev);

const brightness = controls.getControlByName("Brightness");
if (brightness) |ctrl| {
    if (v4l2.Controls.canSetValue(ctrl)) {
        try controls.setValue(ctrl.id, 100);
    } else {
        std.debug.print("Cannot set brightness\n", .{});
    }
} else {
    std.debug.print("Could not find brightness\n", .{});
}
```