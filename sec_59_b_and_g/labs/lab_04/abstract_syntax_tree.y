%{
#include <stddef.h>
#include "tree.h"
int yylex(void);
void yyerror(const char *message);
%}

%union { struct Node *node; }
%define parse.error verbose
%token <node> INT MAIN IF ELSE WHILE RETURN ID NUMBER LE GE EQ NE INVALID
%token <node> '(' ')' '{' '}' ';' '=' '+' '-' '*' '/' '<' '>'
%type <node> program block statements statement declaration init assignment
%type <node> if_statement else_part while_statement return_statement
%type <node> condition relational_operator expression term factor
%start program
%expect 0

%%

program
    : INT MAIN '(' ')' block                 { $$ = make("Program", 1, make("Function: main", 2, make("Type: int", 0), $5)); root = $$; }
    ;

block
    : '{' statements '}'                     { $$ = $2; }
    ;

statements
    : statements statement                   { $$ = append($1, $2); }
    | /* empty */                            { $$ = make("Block", 0); }
    ;

statement
    : declaration                            { $$ = $1; }
    | assignment                             { $$ = $1; }
    | if_statement                           { $$ = $1; }
    | while_statement                        { $$ = $1; }
    | return_statement                       { $$ = $1; }
    ;

declaration
    : INT ID init ';'                        { $$ = make("Declaration", 3, make("Type: int", 0), $2, $3); }
    ;

init
    : '=' expression                         { $$ = $2; }
    | /* empty */                            { $$ = NULL; }
    ;

assignment
    : ID '=' expression ';'                  { $$ = make("Assignment (=)", 2, $1, $3); }
    ;

if_statement
    : IF '(' condition ')' block else_part   { $$ = make("If", 3, $3, make("Then", 1, $5), $6); }
    ;

else_part
    : ELSE block                             { $$ = make("Else", 1, $2); }
    | /* empty */                            { $$ = NULL; }
    ;

while_statement
    : WHILE '(' condition ')' block          { $$ = make("While", 2, $3, $5); }
    ;

return_statement
    : RETURN expression ';'                  { $$ = make("Return", 1, $2); }
    ;

condition
    : expression relational_operator expression { $$ = append(append($2, $1), $3); }
    ;

relational_operator
    : '<'                                    { $$ = $1; }
    | '>'                                    { $$ = $1; }
    | LE                                     { $$ = $1; }
    | GE                                     { $$ = $1; }
    | EQ                                     { $$ = $1; }
    | NE                                     { $$ = $1; }
    ;

expression
    : expression '+' term                    { $$ = make("+", 2, $1, $3); }
    | expression '-' term                    { $$ = make("-", 2, $1, $3); }
    | term                                   { $$ = $1; }
    ;

term
    : term '*' factor                        { $$ = make("*", 2, $1, $3); }
    | term '/' factor                        { $$ = make("/", 2, $1, $3); }
    | factor                                 { $$ = $1; }
    ;

factor
    : ID                                     { $$ = $1; }
    | NUMBER                                 { $$ = $1; }
    | '(' expression ')'                     { $$ = $2; }
    ;

%%
