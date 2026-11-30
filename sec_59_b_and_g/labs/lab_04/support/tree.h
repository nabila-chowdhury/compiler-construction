#ifndef TREE_H
#define TREE_H

/* The representation is private; grammar actions need only Node pointers. */
typedef struct Node Node;
extern Node *root;

/* Create a node with a label and count child pointers (NULL children skipped). */
Node *make(const char *label, int count, ...);
/* Attach a child at the end of a parent's children; return the parent. */
Node *append(Node *parent, Node *child);
void print_tree(const Node *node, int depth);
void free_nodes(void);

#endif
