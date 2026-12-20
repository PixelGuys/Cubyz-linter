const std = @import("std");

const main = @import("main");
const utils = main.utils;

const snakecaseError = "Structs without fields are namespaces and their name should be in snake_case";

pub fn check(ctx: main.Context) void {
	const ast = ctx.ast orelse return;

	var buffer: [2]std.zig.Ast.Node.Index = undefined;
	for (0..ast.nodes.len) |nodeIndex| {
		const node: std.zig.Ast.Node.Index = @fromBackingInt(@intCast(nodeIndex));
		if (ast.nodeTag(node) != .simple_var_decl) continue;
		const varDec = ast.simpleVarDecl(node);
		if (varDec.ast.type_node.unwrap() != null) continue;
		var name = ast.tokenSlice(varDec.ast.mut_token + 1);
		const nameSpan = ast.tokenToSpan(varDec.ast.mut_token + 1);
		if (name.len != 0 and name[0] == '@') {
			name = name[2 .. name.len - 1];
		}

		const rhsNode = varDec.ast.init_node.unwrap() orelse continue;
		const container = ast.fullContainerDecl(&buffer, rhsNode) orelse continue;
		if (container.ast.members.len == 0) continue;

		const containerType = ast.tokenSlice(container.ast.main_token);

		if (!std.mem.eql(u8, containerType, "struct")) { // non-struct can't be namespaces and so always follow PascalCase
			utils.checkPascalCase(ctx, name, nameSpan);
			continue;
		}

		const foundMember = utils.hasMembers(ast, name, container.ast.members);
		if (foundMember) {
			utils.checkPascalCase(ctx, name, nameSpan);
		} else {
			utils.checkSnakeCase(ctx, name, nameSpan, snakecaseError);
		}
	}
}
