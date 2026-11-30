%option noyywrap yylineno nounput noinput never-interactive
%x COMMENT

%{
#include <stdio.h>
#include <string.h>
#include "tree.h"
#ifdef BUILD_AST
#include "abstract_syntax_tree.tab.h"
#else
#include "parse_tree.tab.h"
#endif

static int token_line = 1, comment_line = 1;
static char lexeme[128];
static int emit(int token);
%}

ID      [a-zA-Z_][a-zA-Z0-9_]*
NUMBER  0|[1-9][0-9]*
BADNUM  [0-9][a-zA-Z0-9_]*

%%

[[:space:]]+          { /* Ignore whitespace. */ }
"//"[^\n]*            { /* Ignore single-line comments. */ }
"/*"                  { comment_line = yylineno; BEGIN(COMMENT); }
<COMMENT>"*/"         { BEGIN(INITIAL); }
<COMMENT>\n           { /* Flex tracks line numbers. */ }
<COMMENT>.            { /* Ignore the comment body. */ }
<COMMENT><<EOF>>      { token_line = comment_line; strcpy(lexeme, "unterminated comment");
                         yylval.node = NULL; BEGIN(INITIAL); return INVALID; }

"int"                 { return emit(INT); }
"main"                { return emit(MAIN); }
"if"                  { return emit(IF); }
"else"                { return emit(ELSE); }
"while"               { return emit(WHILE); }
"return"              { return emit(RETURN); }
{ID}                  { return emit(ID); }
{NUMBER}              { return emit(NUMBER); }
{BADNUM}              { return emit(INVALID); }

"<="                  { return emit(LE); }
">="                  { return emit(GE); }
"=="                  { return emit(EQ); }
"!="                  { return emit(NE); }
[(){};=+*/<>-]        { return emit((unsigned char)yytext[0]); }
\x00                  { token_line = yylineno; strcpy(lexeme, "NUL byte");
                         yylval.node = NULL; return INVALID; }
.                     { return emit(INVALID); }
<<EOF>>               { token_line = yylineno; strcpy(lexeme, "end of file");
                         yylval.node = NULL; return 0; }

%%

/* Record the lexeme and supply its parser-specific semantic value. */
static int emit(int token)
{
    token_line = yylineno;
    snprintf(lexeme, sizeof lexeme, "%s", yytext);
    if ((size_t)yyleng >= sizeof lexeme) token = INVALID;
    yylval.node = NULL;
    if (token == ID || token == NUMBER) {
        char label[160];
        snprintf(label, sizeof label, "%s: %s",
                 token == ID ? "Identifier" : "Number", lexeme);
        yylval.node = make(label, 0);
    }
    /* Both parsers receive token nodes; the AST keeps only meaningful ones. */
    else if (token != INVALID && token != 0) yylval.node = make(lexeme, 0);
    return token;
}

/* Report the parser error together with the current token's location. */
void yyerror(const char *message)
{
    fprintf(stderr, "Line %d: %s (found '%s')\n", token_line, message, lexeme);
}
