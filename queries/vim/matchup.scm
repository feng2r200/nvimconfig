; Override outdated vim-matchup after/queries/vim/matchup.scm for modern tree-sitter-vim
; (which removed return/break/continue_statement and renamed elseif/else_statement to *_clause).

(function_definition
  "function" @open.function
  "endfunction" @close.function) @scope.function

((command
  name: (command_name) @mid.function.1)
  (#any-of? @mid.function.1 "retu" "retur" "return"))

(if_statement
  "if" @open.if
  "endif" @close.if) @scope.if

(elseif_clause
  "elseif" @mid.if.1)

(else_clause
  "else" @mid.if.2)

(for_loop
  "for" @open.loop
  "endfor" @close.loop) @scope.loop

(while_loop
  "while" @open.loop
  "endwhile" @close.loop) @scope.loop

((command
  name: (command_name) @mid.loop.1)
  (#any-of? @mid.loop.1 "con" "cont" "conti" "contin" "continu" "continue"))

((command
  name: (command_name) @mid.loop.2)
  (#any-of? @mid.loop.2 "brea" "break"))

(try_statement
  "try" @open.try
  "endtry" @close.try) @scope.try

(catch_clause
  "catch" @mid.try.1)

(finally_clause
  "finally" @mid.try.2)
