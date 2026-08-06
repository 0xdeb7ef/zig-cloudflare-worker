const std = @import("std");

var buffer: [512]u8 = undefined;

var message: []u8 = undefined;

extern "env" fn add(u32, u32) u32;

export fn generate_message() void {
    var writer: std.Io.Writer = .fixed(&buffer);

    const result = add(7, 3);
    writer.print("This should be 10: {d}\n", .{result}) catch unreachable;
    writer.flush() catch unreachable;

    message = buffer[0..writer.end];
}
export fn message_ptr() u32 {
    return @intFromPtr(message.ptr);
}
export fn message_len() u32 {
    return message.len;
}
