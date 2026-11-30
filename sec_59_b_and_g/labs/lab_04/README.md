# Bison lab: CST and AST construction

## Learning objectives
1. Specify a context-free grammar in Bison and recognize valid programs.
2. Create a concrete syntax tree using semantic actions.
3. Change the semantic actions (not the grammar) to create an abstract syntax tree.

## Files to study
- `parse_tree.y` — complete concrete syntax tree implementation.
- `abstract_syntax_tree.y` — complete abstract syntax tree implementation.

The four files in `support/` are provided infrastructure, not lab exercises. The shared scanner is written in Flex. The shared driver reads the file and prints the tree. The tree library stores children in a dynamic array and cleans up all allocated nodes, including discarded tokens and nodes created before a syntax error. Do not modify these files for the lab.

## Build and run (without Make)
Install a C compiler (GCC or Clang), Flex and Bison (3.x recommended). Python 3 is optional for automated tests.
On Ubuntu: `sudo apt install gcc flex bison python3`.
On macOS, a recent Bison may be installed through Homebrew; use the version that supports `%define parse.error verbose`. The macOS system Bison 2.3 requires the legacy `%error-verbose` directive instead.

Run all commands from the directory containing the two `.y` files.

### Concrete syntax tree (CST)
```sh
bison -d parse_tree.y
flex -o cst_lexer.c support/lexer.l
gcc -std=c11 -I. -Isupport parse_tree.tab.c cst_lexer.c support/tree.c support/main.c -o parse_tree
./parse_tree example.c
```

### Abstract syntax tree (AST)
```sh
bison -d abstract_syntax_tree.y
flex -o ast_lexer.c support/lexer.l
gcc -std=c11 -I. -Isupport -DBUILD_AST abstract_syntax_tree.tab.c ast_lexer.c support/tree.c support/main.c -o abstract_syntax_tree
./abstract_syntax_tree example.c
```

`bison -d` generates the parser C file and token header. `flex -o` generates the scanner C file. GCC compiles and links those files with the supporting C files. `-DBUILD_AST` selects the AST token header in the scanner and the AST output heading in the driver. The two scanners come from the same Flex specification. The scanner uses `%option noyywrap`, so no Flex runtime library flag is needed.

### Optional automated tests
After building both executables:
```sh
python3 tests.py
```

For additional compiler diagnostics, add `-Wall -Wextra` to the GCC commands. Older Flex versions may produce a nonfatal signed/unsigned comparison warning in generated C code; do not edit the generated files.

Both parsers accept the same small C subset as the earlier lab: `int main()`, blocks, integer declarations (with optional initialization), assignment, if/else and while with braced bodies, return, relational conditions and arithmetic expressions. This is not a full C compiler and does not perform semantic analysis.

## The only tree operations to learn

- `make("Label", n, child1, ..., childN)` constructs a new node with its children in order. `make("Label", 0)` creates a leaf. A NULL child is omitted. The count describes the number of arguments, not necessarily the number of attached children.
- `append(parent, child)` adds a child to an existing node and returns the parent. A NULL child is omitted. It is used to collect AST statements and attach comparison operands.
- `$$` is the semantic value of the left-hand side. `$1`, `$2`, ... are the values of the corresponding right-hand-side symbols. Here they are pointers to tree nodes (or NULL for an omitted AST element).
- `root` is the completed program tree.

## Compare one rule

CST:
```yacc
expression : expression '+' term { $$ = make("Expression", 3, $1, $2, $3); }
```
AST:
```yacc
expression : expression '+' term { $$ = make("+", 2, $1, $3); }
```
The CST preserves all three grammar symbols; the AST makes the operator the parent of its two operands. Both parsers use identical productions. Explicit `$$ = $1` actions are retained for teaching, even though Bison would supply them by default.

## Intentional changes from the original
The expression, term, and statement-list productions use left recursion, supported by Bison's bottom-up parser. The accepted syntax is intended to remain the same; the grammar is no longer LL(1), and CST shape changes to match the new grammar. AST arithmetic retains ordinary precedence and left associativity; AST blocks retain statements in source order. Both parsers now receive all token nodes; unused nodes are cleaned up even when not attached to the AST. Diagnostic wording may differ because the token declarations omit display aliases.

## Corrections and verification status
The user's local build successfully generated both parsers and scanners, compiled and ran the CST, and reported an undeclared `NULL` in the AST parser. This revision adds `<stddef.h>` to the AST prologue, uses the modern Bison error directive in both parsers, and removes the Makefile. Grammar rules, semantic actions and supporting C/Flex files are unchanged. The shared C files and the AST prologue's use of NULL were checked with GCC and Clang. Full corrected builds and runtime tests are not yet verified: Flex and Bison are not installed in the authoring environment. Run the commands above and the optional tests locally.
