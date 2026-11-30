#include "tree.h"
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>

struct Node {
    char label[160];
    Node **children;
    size_t count, capacity;
    Node *allocated;
};

static Node *all_nodes = NULL;

static void *checked(void *p)
{
    if (!p) { perror("allocation"); exit(EXIT_FAILURE); }
    return p;
}

Node *append(Node *parent, Node *child)
{
    if (!child) return parent;
    if (parent->count == parent->capacity) {
        parent->capacity = parent->capacity ? 2 * parent->capacity : 4;
        parent->children = checked(realloc(parent->children,
                            parent->capacity * sizeof *parent->children));
    }
    parent->children[parent->count++] = child;
    return parent;
}

Node *make(const char *label, int count, ...)
{
    Node *n = checked(calloc(1, sizeof *n));
    snprintf(n->label, sizeof n->label, "%s", label);
    n->allocated = all_nodes;
    all_nodes = n;
    va_list args;
    va_start(args, count);
    for (int i = 0; i < count; i++) append(n, va_arg(args, Node *));
    va_end(args);
    return n;
}

void print_tree(const Node *n, int depth)
{
    if (!n) return;
    printf("%*s%s%s\n", depth * 4, "", depth ? "|-- " : "", n->label);
    for (size_t i = 0; i < n->count; i++) print_tree(n->children[i], depth + 1);
}

void free_nodes(void)
{
    while (all_nodes) {
        Node *n = all_nodes;
        all_nodes = n->allocated;
        free(n->children);
        free(n);
    }
}
