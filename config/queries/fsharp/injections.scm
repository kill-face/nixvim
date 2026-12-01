; extends

; SQL language injections in F# strings via (*language=tsql*) or //language=tsql.
; Supports regular ("..."), verbatim (@"..."), triple-quoted ("""..."""), and
; interpolated ($"...", $@"...", @$"...", $"""...""") string literals.

; ---------------------------------------------------------------------------
; 1. Comment immediately before the string:
;    let sql = (*language=tsql*) """..."""
; ---------------------------------------------------------------------------

([(block_comment) (line_comment)] @_marker
  . (const (triple_quoted_string) @injection.content)
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^\"\"\"")
  (#offset! @injection.content 0 3 0 -3)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (const (triple_quoted_string (format_triple_quoted_string) @injection.content))
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^%$\"\"\"")
  (#offset! @injection.content 0 4 0 -3)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (const (string) @injection.content)
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^\"")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (const (verbatim_string) @injection.content)
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^@\"")
  (#offset! @injection.content 0 2 0 -1)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (const (string (format_string) @injection.content))
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^%$\"")
  (#offset! @injection.content 0 2 0 -1)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (const (string (format_string) @injection.content))
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^[%$@][%$@]\"")
  (#offset! @injection.content 0 3 0 -1)
  (#set! injection.language "sql"))

; ---------------------------------------------------------------------------
; 2. Comment before backward pipe:
;    query (*language=tsql*) <| """..."""
; ---------------------------------------------------------------------------

([(block_comment) (line_comment)] @_marker
  . (infix_op) @_op
  . (const (triple_quoted_string) @injection.content)
  (#eq? @_op "<|")
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^\"\"\"")
  (#offset! @injection.content 0 3 0 -3)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (infix_op) @_op
  . (const (triple_quoted_string (format_triple_quoted_string) @injection.content))
  (#eq? @_op "<|")
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^%$\"\"\"")
  (#offset! @injection.content 0 4 0 -3)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (infix_op) @_op
  . (const (string) @injection.content)
  (#eq? @_op "<|")
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^\"")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (infix_op) @_op
  . (const (verbatim_string) @injection.content)
  (#eq? @_op "<|")
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^@\"")
  (#offset! @injection.content 0 2 0 -1)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (infix_op) @_op
  . (const (string (format_string) @injection.content))
  (#eq? @_op "<|")
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^%$\"")
  (#offset! @injection.content 0 2 0 -1)
  (#set! injection.language "sql"))

([(block_comment) (line_comment)] @_marker
  . (infix_op) @_op
  . (const (string (format_string) @injection.content))
  (#eq? @_op "<|")
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^[%$@][%$@]\"")
  (#offset! @injection.content 0 3 0 -1)
  (#set! injection.language "sql"))

; ---------------------------------------------------------------------------
; 3. Comment above a let binding:
;    //language=tsql
;    let sql = """..."""
; ---------------------------------------------------------------------------

([
  (block_comment) @_marker
  (line_comment) @_marker
  (_ (line_comment) @_marker .)
  (declaration_expression (function_or_value_defn (line_comment) @_marker .) .)
]
  . (declaration_expression
      (function_or_value_defn
        body: [
          (const (triple_quoted_string) @injection.content)
          (application_expression
            (tuple_expression . (const (triple_quoted_string) @injection.content)))
        ]))
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^\"\"\"")
  (#offset! @injection.content 0 3 0 -3)
  (#set! injection.language "sql"))

([
  (block_comment) @_marker
  (line_comment) @_marker
  (_ (line_comment) @_marker .)
  (declaration_expression (function_or_value_defn (line_comment) @_marker .) .)
]
  . (declaration_expression
      (function_or_value_defn
        body: [
          (const (triple_quoted_string (format_triple_quoted_string) @injection.content))
          (application_expression
            (tuple_expression . (const (triple_quoted_string (format_triple_quoted_string) @injection.content))))
        ]))
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^%$\"\"\"")
  (#offset! @injection.content 0 4 0 -3)
  (#set! injection.language "sql"))

([
  (block_comment) @_marker
  (line_comment) @_marker
  (_ (line_comment) @_marker .)
  (declaration_expression (function_or_value_defn (line_comment) @_marker .) .)
]
  . (declaration_expression
      (function_or_value_defn
        body: [
          (const (string) @injection.content)
          (application_expression
            (tuple_expression . (const (string) @injection.content)))
        ]))
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^\"")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.language "sql"))

([
  (block_comment) @_marker
  (line_comment) @_marker
  (_ (line_comment) @_marker .)
  (declaration_expression (function_or_value_defn (line_comment) @_marker .) .)
]
  . (declaration_expression
      (function_or_value_defn
        body: [
          (const (verbatim_string) @injection.content)
          (application_expression
            (tuple_expression . (const (verbatim_string) @injection.content)))
        ]))
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^@\"")
  (#offset! @injection.content 0 2 0 -1)
  (#set! injection.language "sql"))

([
  (block_comment) @_marker
  (line_comment) @_marker
  (_ (line_comment) @_marker .)
  (declaration_expression (function_or_value_defn (line_comment) @_marker .) .)
]
  . (declaration_expression
      (function_or_value_defn
        body: [
          (const (string (format_string) @injection.content))
          (application_expression
            (tuple_expression . (const (string (format_string) @injection.content))))
        ]))
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^%$\"")
  (#offset! @injection.content 0 2 0 -1)
  (#set! injection.language "sql"))

([
  (block_comment) @_marker
  (line_comment) @_marker
  (_ (line_comment) @_marker .)
  (declaration_expression (function_or_value_defn (line_comment) @_marker .) .)
]
  . (declaration_expression
      (function_or_value_defn
        body: [
          (const (string (format_string) @injection.content))
          (application_expression
            (tuple_expression . (const (string (format_string) @injection.content))))
        ]))
  (#match? @_marker "\\c^%(//|\\(\\*)\\s*language\\s*[=]\\s*t?sql\\s*%(\\*\\))?$")
  (#lua-match? @injection.content "^[%$@][%$@]\"")
  (#offset! @injection.content 0 3 0 -1)
  (#set! injection.language "sql"))
