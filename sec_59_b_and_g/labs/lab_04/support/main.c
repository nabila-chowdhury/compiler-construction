#include <stdio.h>
#include <stdlib.h>
#include "tree.h"

Node *root = NULL;
extern FILE *yyin;
int yyparse(void);
int yylex_destroy(void);

/* Run the selected parser, display its tree, then release all memory. */
int main(int argc, char *argv[])
{
    if (argc != 2) {
        fprintf(stderr, "Usage: %s input.c\n", argv[0]);
        return EXIT_FAILURE;
    }
    yyin = fopen(argv[1], "r");
    if (!yyin) { perror(argv[1]); return EXIT_FAILURE; }
    FILE *input = yyin;
    int status = yyparse();
    yylex_destroy();
    fclose(input);
    if (status == 0) {
        puts("ACCEPTED: syntax is valid for the lab grammar.");
#ifdef BUILD_AST
        puts("Abstract Syntax Tree (AST):");
#else
        puts("Concrete Parse Tree (CST):");
#endif
        print_tree(root, 0);
    }
    free_nodes();
    return status == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
