const std = @import("std");

const main = @import("main");
const utils = main.utils;

pub fn check(ctx: main.Context) void {
	const lastSep = if (std.mem.lastIndexOfScalar(u8, ctx.filePath, std.Io.Dir.path.sep)) |sep| sep + 1 else 0;
	const fileName = ctx.filePath[lastSep..];

	if (std.mem.endsWith(u8, fileName, ".zig") and ctx.ast != null) {
		const ast = ctx.ast.?;
		const structName = fileName[0..(fileName.len - ".zig".len)];
		const foundMember = utils.hasMembers(ast, structName, ast.rootDecls());
		if (foundMember) {
			utils.checkPascalCase(ctx, structName, null);
		} else {
			utils.checkSnakeCase(ctx, structName, null, "This file name should be snake_case");
		}
	} else {
		utils.checkSnakeCase(ctx, fileName, null, "This file name should be snake_case");
	}
}
