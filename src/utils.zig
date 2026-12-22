const std = @import("std");

const main = @import("main");

pub fn checkSnakeCase(ctx: main.Context, name: []const u8, span: ?std.zig.Ast.Span, errorMessage: []const u8) void {
	const errorLocation: main.ErrorLocation = if (span) |s| .fromSpan(s) else .file;
	if (name.len == 0) {
		ctx.printError("@\"\" is not a valid container name.", errorLocation);
		return;
	}

	if (std.mem.eql(u8, name, "_list")) return; // needed for file name: _list.zig

	if (!std.ascii.isLower(name[0])) {
		ctx.printError(errorMessage, errorLocation);
		return;
	}

	for (name) |c| {
		if (std.ascii.isUpper(c) or (!std.ascii.isAlphanumeric(c) and c != '_' and c != ':')) {
			ctx.printError(errorMessage, errorLocation);
			return;
		}
	}
}

pub fn checkPascalCase(ctx: main.Context, name: []const u8, span: ?std.zig.Ast.Span) void {
	const errorLocation: main.ErrorLocation = if (span) |s| .fromSpan(s) else .file;
	if (name.len == 0) {
		ctx.printError("@\"\" is not a valid container name.", errorLocation);
		return;
	}

	if (std.ascii.isLower(name[0])) {
		ctx.printError("Container names should be in PascalCase", errorLocation);
		return;
	}

	for (name) |c| {
		if (!std.ascii.isAlphanumeric(c)) {
			ctx.printError("Container names should be in PascalCase", errorLocation);
			return;
		}
	}
}

pub fn hasMembers(ast: std.zig.Ast, name: []const u8, members: []const std.zig.Ast.Node.Index) bool {
	for (members) |index| {
		const tag = ast.nodeTag(index);
		if (tag == .container_field_init or tag == .container_field_align) {
			return true;
		}

		// we also need to check for functions where the first parameter is the container.
		var fnBuffer: [1]std.zig.Ast.Node.Index = undefined;
		const fnProto = ast.fullFnProto(&fnBuffer, index) orelse continue;
		if (fnProto.ast.params.len < 1) continue;
		const param = fnProto.ast.params[0];
		if (std.mem.eql(u8, ast.getNodeSource(param), name)) {
			return true;
		}
	}
	return false;
}
