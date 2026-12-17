/* QuectoC Part 1 Scanner. */
%option noyywrap noinput nounput never-interactive nodefault
%x COMMENT STRING

/* c code to be copied straight to the generated file */
%{
#include <stdio.h>

static unsigned line = 1, column = 1;
static unsigned start_line, start_column;
static unsigned comment_line, comment_column;
static unsigned string_line, string_column;
static unsigned tokens = 0, errors = 0;

static void locate(void);
static void emit(const char *kind);
static void error_at(unsigned l, unsigned c, const char *reason);

#define YY_USER_ACTION locate();
%}

/* patterns to be used as rules */
DIGIT   [0-9]
LETTER  [A-Za-z_]
IDENT   {LETTER}({LETTER}|{DIGIT})*
HEXDIGIT [0-9A-Fa-f]
HEX 0[xX]{HEXDIGIT}+
BADNUM  ({DIGIT}[A-Za-z0-9_.]*|"."{DIGIT}[A-Za-z0-9_.]*)

%%
"let"          { emit("KW_LET"); }
"int"          { emit("KW_INT"); }
"print"        { emit("KW_PRINT"); }
"if"           { emit("KW_IF"); }
"else"         { emit("KW_ELSE"); }
"for"          { emit("KW_FOR"); }
"while"        { emit("KW_WHILE"); }
{IDENT}        { emit("IDENTIFIER"); }
{DIGIT}+       { emit("INT_LITERAL"); }
{HEX}          { emit("INT_LITERAL"); }
{BADNUM}       { error_at(start_line, start_column, "invalid integer spelling"); }
"=="           { emit("EQ"); }
"<="           { emit("LE"); }
"<"            { emit("LT"); }
"!="           { emit("NE"); }
">"            { emit("GT"); }
">="           { emit("GE"); }
"%"            { emit("PERCENT");}
"="            { emit("ASSIGN"); }
"+"            { emit("PLUS"); }
"-"            { emit("MINUS"); }
"*"            { emit("STAR"); }
"/"            { emit("SLASH"); }
";"            { emit("SEMICOLON"); }
"("            { emit("LPAREN"); }
")"            { emit("RPAREN"); }
"{"            { emit("LBRACE"); }
"}"            { emit("RBRACE"); }
"\""           { 
    string_line = start_line;
    string_column = start_column;
    emit("STRING_BEGIN");
    BEGIN(STRING);
}

"//"[^\n]*     { /* Skip a line comment. */ }
"/*"           {
    comment_line = start_line;
    comment_column = start_column;
    BEGIN(COMMENT);
}

<COMMENT>"*/"  { BEGIN(INITIAL); }
<COMMENT>[^*\n]+ { /* Skip comment text. */ }
<COMMENT>"*"   { /* A star that did not close the comment. */ }
<COMMENT>\n    { /* locate() already counted this newline. */ }
<COMMENT><<EOF>> {
    error_at(comment_line, comment_column, "unterminated block comment");
    BEGIN(INITIAL);
    yyterminate();
}


<STRING>[^"\r\n]+   { emit("STRING_TEXT"); }
<STRING>\"          {
    emit("STRING_END");
    BEGIN(INITIAL);
}
<STRING>(\r\n|\r|\n) {
    error_at(string_line, string_column, "unterminated string");
    BEGIN(INITIAL);
}
<STRING><<EOF>>     {
    error_at(string_line, string_column, "unterminated string");
    BEGIN(INITIAL);
    yyterminate();
}


[ \t\r\n]+    { /* locate() still counts skipped characters. */ }
.              { error_at(start_line, start_column, "unexpected character"); }
%%

static void locate(void) {
    start_line = line;
    start_column = column;
    for (int i = 0; i < yyleng; ++i) {
        if (yytext[i] == '\n') {
            ++line;
            column = 1;
        } else {
            ++column;
        }
    }
}

static void emit(const char *kind) {
    printf("%u:%u  %s  %s\n", start_line, start_column, kind, yytext);
    ++tokens;
}

static void error_at(unsigned l, unsigned c, const char *reason) {
    fprintf(stderr, "%u:%u  LEX_ERROR  %s\n", l, c, reason);
    ++errors;
}

int main(void) {
    yylex();
    yylex_destroy();
    printf("%s tokens=%u errors=%u\n",
           errors ? "SCAN_ERROR" : "SCAN_OK", tokens, errors);
    return errors ? 1 : 0;
}
