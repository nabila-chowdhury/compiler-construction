%{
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
    : INT MAIN '(' ')' block                 { $$ = make("Program", 5, $1, $2, $3, $4, $5); root = $$; }
    ;

block
    : '{' statements '}'                     { $$ = make("Block", 3, $1, $2, $3); }
    ;

statements
    : statements statement                   { $$ = make("Statements", 2, $1, $2); }
    | /* empty */                            { $$ = make("Statements", 1, make("epsilon", 0)); }
    ;

statement
    : declaration                            { $$ = make("Statement", 1, $1); }
    | assignment                             { $$ = make("Statement", 1, $1); }
    | if_statement                           { $$ = make("Statement", 1, $1); }
    | while_statement                        { $$ = make("Statement", 1, $1); }
    | return_statement                       { $$ = make("Statement", 1, $1); }
    ;

declaration
    : INT ID init ';'                        { $$ = make("Declaration", 4, $1, $2, $3, $4); }
    ;

init
    : '=' expression                         { $$ = make("Init", 2, $1, $2); }
    | /* empty */                            { $$ = make("Init", 1, make("epsilon", 0)); }
    ;

assignment
    : ID '=' expression ';'                  { $$ = make("Assignment", 4, $1, $2, $3, $4); }
    ;

if_statement
    : IF '(' condition ')' block else_part   { $$ = make("IfStatement", 6, $1, $2, $3, $4, $5, $6); }
    ;

else_part
    : ELSE block                             { $$ = make("ElsePart", 2, $1, $2); }
    | /* empty */                            { $$ = make("ElsePart", 1, make("epsilon", 0)); }
    ;

while_statement
    : WHILE '(' condition ')' block          { $$ = make("WhileStatement", 5, $1, $2, $3, $4, $5); }
    ;

return_statement
    : RETURN expression ';'                  { $$ = make("ReturnStatement", 3, $1, $2, $3); }
    ;

condition
    : expression relational_operator expression { $$ = make("Condition", 3, $1, $2, $3); }
    ;

relational_operator
    : '<'                                    { $$ = make("RelOp", 1, $1); }
    | '>'                                    { $$ = make("RelOp", 1, $1); }
    | LE                                     { $$ = make("RelOp", 1, $1); }
    | GE                                     { $$ = make("RelOp", 1, $1); }
    | EQ                                     { $$ = make("RelOp", 1, $1); }
    | NE                                     { $$ = make("RelOp", 1, $1); }
    ;

expression
    : expression '+' term                    { $$ = make("Expression", 3, $1, $2, $3); }
    | expression '-' term                    { $$ = make("Expression", 3, $1, $2, $3); }
    | term                                   { $$ = make("Expression", 1, $1); }
    ;

term
    : term '*' factor                        { $$ = make("Term", 3, $1, $2, $3); }
    | term '/' factor                        { $$ = make("Term", 3, $1, $2, $3); }
    | factor                                 { $$ = make("Term", 1, $1); }
    ;

factor
    : ID                                     { $$ = make("Factor", 1, $1); }
    | NUMBER                                 { $$ = make("Factor", 1, $1); }
    | '(' expression ')'                     { $$ = make("Factor", 3, $1, $2, $3); }
    ;

%%
