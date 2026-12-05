lexer grammar RuneScriptLexer;

@members {
private int depth = 0;
public boolean parameterizedStrings = false;
}

// symbols
LPAREN      : '(' ;
RPAREN      : ')' ;
COLON       : ':' ;
SEMICOLON   : ';' ;
COMMA       : ',' ;
LBRACK      : '[' ;
RBRACK      : ']' ;
LBRACE      : '{' ;
RBRACE      : '}' ;
PLUS        : '+' ;
MINUS       : '-' ;
MUL         : '*' ;
DIV         : '/' ;
MOD         : '%' ;
AND         : '&' ;
OR          : '|' ;
EQ          : '=' ;
EXCL        : '!' ;
DOLLAR      : '$' ;
CARET       : '^' ;
TILDE       : '~' ;
AT          : '@' ;
GT          : '>' {if (depth > 0) {setType(STRING_EXPR_END); popMode();}} ;
GTE         : '>=' {depth == 0}? ;
LT          : '<' ;
LTE         : '<=' ;
INCREMENT   : '++' ;
DECREMENT   : '--' ;

// keywords
IF          : 'if' ;
ELSE        : 'else' ;
WHILE       : 'while' ;
CASE        : 'case' ;
DEFAULT     : 'default' ;
RETURN      : 'return' ;
CALC        : 'calc' ;
DEF_TYPE    : 'def_' IDENTIFIER ;
SWITCH_TYPE : 'switch_' IDENTIFIER ;

// literals
INTEGER_LITERAL : '-'? Digit+ ;
HEX_LITERAL     : '0' [xX] [0-9a-fA-F]+ ;
COORD_LITERAL   : Digit+ '_' Digit+ '_' Digit+ '_' Digit+ '_' Digit+ ;
BOOLEAN_LITERAL : 'true' | 'false' ;
CHAR_LITERAL    : '\'' (CharEscapeSequence | ~['\\\r\n]) '\'' ;
NULL_LITERAL    : 'null' ;

// comments
LINE_COMMENT    : '//' .*? ('\n' | EOF) -> channel(HIDDEN) ;
BLOCK_COMMENT   : '/*' .*? '*/' -> channel(HIDDEN) ;

// a basic digit rule
fragment Digit
    : [0-9]
    ;

// allows escaping specific characters in a char literal
fragment CharEscapeSequence
    : '\\' ('\\' | '\'')
    ;

// special
QUOTE_OPEN      : '"' {depth++;} -> pushMode(String) ;
IDENTIFIER      : [a-zA-Z0-9_.:]+ ;
WHITESPACE      : [ \t\n\r]+ -> channel(HIDDEN) ;

// string interpolation support
mode String ;

QUOTE_CLOSE         : '"' {depth--;} -> popMode ;
STRING_TEXT         : (StringEscapeSequence | ~('\\' | '"' | '<' | '\r' | '\n'))+ ;
STRING_TAG          : '<' Tag ('=' ~('<' | '>')+)? '>' ;
STRING_CLOSE_TAG    : '</' Tag '>' ;
STRING_PARTIAL_TAG  : '<' Tag '=' ;
STRING_P_TAG        : '<p,' ~('<' | '>')+ '>'  ;
STRING_EXPR_START   : '<' -> pushMode(DEFAULT_MODE) ;
STRING_EXPR_END     : '>' ;

// parameter tag heads include cond's condition so comparison operators are not treated as delimiters
STRING_PARAMETER_TAG_START
    : '<' ('switch,' | 'cond,' ~[,"\r\n]* ',' | 'text_pronoun(') {parameterizedStrings}? -> pushMode(ParameterTag) ;

// parameter references exclude '(' so <str_name()> is an expression and <str_name> is a parameter reference
STRING_PARAMETER_REFERENCE
    : '<' ParameterTypePrefix ~[<>(=,"\r\n]* '>' {parameterizedStrings}? ;

// assignment heads stop at '=' so the value can contain parentheses and interpolated expressions
STRING_PARAMETER_ASSIGN_START
    : '<' ParameterTypePrefix ~[<>()=,"\r\n]* '=' {parameterizedStrings}? -> pushMode(ParameterValue) ;

mode ParameterTag ;

PARAMETER_TEXT       : ('\\' [<>] | ~[<>\r\n])+ ;
PARAMETER_OPEN       : '<' -> pushMode(ParameterTag) ;
PARAMETER_CLOSE      : '>' -> popMode ;

// assignment values allow interpolated expressions, while complete display tags remain text
mode ParameterValue ;

VALUE_TAG           : ('<' Tag ('=' ~('<' | '>')+)? '>' | '</' Tag '>') -> type(PARAMETER_TEXT) ;
VALUE_TEXT          : ('\\' [<>] | ~[<>\r\n])+ -> type(PARAMETER_TEXT) ;
VALUE_EXPR_START    : '<' -> type(STRING_EXPR_START), pushMode(DEFAULT_MODE) ;
VALUE_CLOSE         : '>' -> type(PARAMETER_CLOSE), popMode ;

fragment ParameterTypePrefix
    : 'int'
    | 'long'
    | 'str'
    | 'bool'
    ;

// allows escaping specific characters in a string
fragment StringEscapeSequence
    : '\\' ('\\' | '"' | '<')
    ;

// possible tags used in strings
fragment Tag
    : 'br'
    | 'col'
    | 'str'
    | 'shad'
    | 'u'
    | 'img'
    | 'gt'
    | 'lt'
    | 'at'
    | 'n'
    | 'shy'
    | 'nbh'
    ;
