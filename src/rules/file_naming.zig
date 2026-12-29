const std = @import("std");

const main = @import("main");
const utils = main.utils;

pub fn check(ctx: main.Context) void {
	const lastSep = if (std.mem.lastIndexOfScalar(u8, ctx.filePath, std.Io.Dir.path.sep)) |sep| sep + 1 else 0;
	const fileName = ctx.filePath[lastSep..];

	if (std.mem.eql(u8, fileName, "_list.zig")) return;
	if (std.mem.eql(u8, fileName, "_template.zig")) return;

	if (std.mem.endsWith(u8, fileName, ".zig") and ctx.ast != null) {
		const ast = ctx.ast.?;
		const structName = fileName[0..(fileName.len - ".zig".len)];
		if (utils.hasFields(ast, structName, ast.rootDecls())) {
			utils.checkPascalCase(ctx, structName, null);
		} else {
			utils.checkSnakeCase(ctx, structName, null, "This file name should be snake_case");
		}
	} else {
		const lastDot = if (std.mem.lastIndexOfScalar(u8, fileName, '.')) |dot| dot else fileName.len;
		utils.checkSnakeCase(ctx, fileName[0..lastDot], null, "This file name should be snake_case");
	}
}
