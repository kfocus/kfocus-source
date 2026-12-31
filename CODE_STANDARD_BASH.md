# Kubuntu Focus Bash Code Standard

## Overview
This document describes the Bash code standard used by Kubuntu Focus and in the
`kfocus-source` repository. This was influenced by the [Google Shell Style
Guide][_0090], but there are some significant differences.

## Table of Contents
+ 1 [When to use Bash](#1-when)
+ 2 [Grammar Definitions](#3-grammar)
  + 2.1 Tokens
  + 2.2 Expressions
  + 2.3 Declarations
  + 2.4 Statements
  + 2.5 Blocks
  + 2.6 Control Structures
  + 2.7 Directives
+ 3 [File Setup](#3-filesetup)
  + 3.1 [Example App](#3-1-filesetup-example)
  + 3.2 [File Extensions](#3-2-filesetup-extensions)
  + 3.3 [File Headers](#3-3-filesetup-headers)
  + 3.4 [File Structure](#3-4-filesetup-structure)
  + 3.5 [Common Routines](#3-5-filesetup-common)
  + 3.6 [Strategies](#3-6-filesetup-strategies)
+ 4 [Output, Exit, and Return Values](#4-output)
+ 5 [Syntax](#5-syntax)
  + 5.1 [Spaces](#5-1-syntax-spaces)
  + 5.2 [Variable Declaration and Assignment](#5-2-syntax-vars)
  + 5.3 [Function Declaration](#5-3-syntax-functions)
+ 6 [Comments](#6-comments)
  + 6.1 [Single-Line Comments](#6-1-comments-single)
  + 6.2 [Multi-Line Comments](#6-2-comments-multi)
  + 6.3 [TODO Comments](#6-3-comments-todo)
  + 6.4 [Block Comments](#6-4-comments-block)

## 1. When to use Bash {#1-when}
+ Bash is the only shell scripting language permitted for executables, except in
  the case of legacy Debian packaging that may require Bourne shell.
+ Use Bash for wrapper scripts, Debian package scripts, small utilities, and
  scripts that glue together many other executables and utilities.
+ Avoid scripts that string together more than two `kdialog` windows. Instead,
  prefer C++ or PyQt to create a KDE-compatible single-window interface.
+ Avoid using Bash if performance is important.

## 2 Grammar Definitions
Before we get into the standard, let's first identify the grammar of
launguages using JavaScript examples.

Language is created using building blocks. These include, from smallest to
largest: Tokens, Expressions, Declarations, Statements, Blocks, Control
Structures, and Directives.

### 2.1 Tokens
Also called "Lexical Elements," tokens are the the "vocabulary" or smallest
meaningful units of a language, governed by the language's grammar. These
include:

+ Keywords like `if` or `return` that have meaning in the language. These are
  also often called "reservered words."
+ Symbols, also called Identifiers, are variable names or block labels. For
  example, in the expression `int = 3`, `int` is the variable.
+ Literal values such as `42` or `hello`.
+ Operators:
  + Assignment like `=` used to assign values.
  + Comparison like `===`, `<`, or `>=` used to compare values.
  + Modifiers  like `+`, `-`, or `++` use to change values.
+ Delimiters like `;` or `,` used to separate expression or fields.

### 2.2 Expressions
Expressions are combinations of literal values, variables, and operators that
evaluate to produce a single value. Unlike statements, expressions are
"phrases" that answer a question rather than give a command. Examples include
`1 + 2`, or `int <= 23` or `getActiveColorFn()`.

### 2.3 Declarations
A declaration defines one or more proprties of a Symbol. In JavaScript,
declarations define scope, mutability, value, and type. See 2.1.5, Blocks, for
an example of scope declaration.

TODO: REWRITE IN BASH
```javascript
// Code 2.3-1: Declarations
let xInt, yInt;          // Declare scope, mutability
let fooInt     = 2;      // Declare scope, mutability, value, type
const nameStr  = 'fred'; // "
let myList     = [];     // "
function fooFn () {}     // "

// Declaration of a label
MY_LABEL: { console.log( 'inside MY_LABEL block' ); }
```

### 2.4 Statements
Statements are complete, standalone instructions that direct the change of a
state or an action. In JavaScript, every statement can and should be terminated
by a semicolon.

TODO: REWRITE IN BASH
```javascript
// Code 2.4-1: Statemeents
let xInt = 25;                // Assignments are also statements
console.log( 'Hello world' ); // This statement prints to the console

// Declare and define a function named 'fn'
function fooFn () {
  return 33; // This is a statement inside a function
}
```

### 2.5 Blocks
Blocks are containers that group multiple statements and declarations into a
single unit. They may be used to contain the scope of a variable and to group
together expressions that should occur only when a condition is met.

in JavaScript, all blocks are defined by curly braces. The scope of a variable
or label is determined by where its existence is declared.

TODO: REWRITE IN BASH

```javascript
// Code 2.5-1: Blocks and Scope

// Assign xInt, yInt variables in the outer-most scope
let xInt = 96, yInt = 33;

// OUTER_LOOP is a label for the `for` block
// The `xInt` loop variable is re-scoped within this block
OUTER_LOOP: for ( let xInt = 0; xInt < 10; xInt++ ) {
  // INNTER_LOOP is a label for the `for` block
  // The `yInt` loop variable is re-scoped within this block
  INNER_LOOP: for ( let yInt = 5; yInt > 0; yInt-- ) {
    console.log( `(xInt, yInt) is (${x}, ${y})` );
    if ( xInt === 1 && yInt === 3 ) {
      console.log( 'This block executes when a specific condition is met.' );
      console.log( 'This statement is in the same block.' );
    }
  }
}

// xInt and yInt revert to outer-most scope for this functional block
function printXyFn () {
  console.log( `(xInt, yInt) is (${xInt}, ${yInt})` );
}
printXyFn(); // Prints (96,33)

xInt=0;
printXyFn(); // Prints (0,33)
```

### 2.6 Control Structures
Control Structures are compound statements that govern the flow of the program,
deciding whether, when, or how many times other statements will run. Examples
include `if-else`, `switch`, `for`, or `while` blocks.

### 2.7 Directives
Directives are rules or settings that are parsed before the code is run. This
includes pragmas like `use strict` used to enforce stricter rules, or the ES6
`import` statement. It also includes many CLI switches that may be set on Node.js.

Node.js `require` statement are not directives because they are evaluated at run
time and can be called inside control structures.

## 3. File Setup {#3-filesetup}
### 3.1 Example App {#3-1-filesetup-example}
Many of the concepts discussed below are provided in the example app found in
`package-main/usr/lib/kfocus/bin/kfocus-example-app`.

### 3.2 File Extensions {#3-2-filesetup-extensions}
+ When used as a user-invoked executable, prefer no extension.
+ When used as a Bash source, prefer the `.bash` extension.
+ The extensions `.source` and `.sh` are deprecated.

### 3.3 File Headers {#3-3-filesetup-headers}
When creating a new Bash script, use the following header at the top. We wrap
the header in a `_echoHelpFn` function so it can easily be reused in a
`<script-name> -h` call.

```bash
#!/bin/bash
set -u;

## BEGIN _echoHelpFn {
_echoHelpFn () {
  cat << 'EOS' >&2;
# Copyright <years> MindShare Inc.
#
# Written for the Kubuntu Focus by <authors>
# <additional notes>
#
# Name     : <file-name>
# Summary  : <script use definition>
# Purpose  : <what does this do>
# Example  : <show example calls>
# License  : GPLv2
# Run By   : <what user or app calls this file>
# Spec     : <ticket #s or PRs>
#
EOS
}
## . END _echoHelpFn }
```

### 3.4 File Structure {#3-4-filesetup-structure}
Most shell apps should have the following structure to facilitate test
development and provide consistency. We use `set -u;` to throw errors on
undefined variables. We DO NOT use `set -e` to exit on errors, however. Test or
trap errors instead. See `kfocus-example-app` as a more complete example.

```bash
#!/bin/bash
set -u;

## BEGIN _echoHelpFn {
_echoHelpFn () { ... } # <= See Header section, above
## . END _echoHelpFn }

## BEGIN _importCommonFn {
_importCommonFn () { ... } # <= Import common.2.source
## . END _importCommonFn }

# <OTHER FUNCTION DECLARATIONS>

## BEGIN _mainFn {
_mainFn () { ... } # <= This is the main function
## . END _mainFn }

## BEGIN set global vars {
# <= Declare file-scope vars
declare _userId _binName _binDir _baseName _baseDir;

# <= Set values that will load for tests
_userId="$(id -u)";
## . END set global vars }

## BEGIN Run main if script is not sourced {
# <= This is only run if not sourced.
# <= When sourced by a test unit, these values must be set elsewhere.
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  _binName="$(  readlink -f "$0"       )" || exit 101;
  _binDir="$(   dirname  "${_binName}" )" || exit 101;
  _baseDir="$(  dirname  "${_binDir}"  )" || exit 101;
  _baseName="$( basename "${_binName}" )" || exit 101;
  _importCommonFn;
  _mainFn "$@";
fi
## . END Run main if script is not sourced }
```

Terminate all statements with a semicolon statements with a semicolon.

### 3.5 Common Routines {#3-5-filesetup-common}
We have created common routines found in `lib/common.2.source`. Please use these
as illustrated in the example app. Following existing conventions makes it far
easier to build solutions and create tests. All common symbols use the `_cm2`
prefix to assist in readability.

### 3.6 Strategies {#3-6-filesetup-strategies}
For more complex scenarios (large subsystems, for instance), the following
strategies should be kept in mind:

+ Use public and private functions. Public functions should only call private
  functions. Private functions should only call other private functions.
+ Avoid side effects. Have low-level component functions that do one thing
  well, then have a higher-level function combine them. Try to ensure there
  is a single source of truth for state data in the project.
+ While it is useful to commonize and test complex functions, don't overdo it.
  Sometimes using a few clear lines of code beats using an abstraction.
+ Avoid deep data structures. Anything over 2 levels deep is strongly
  discouraged. Instead, refactor to use gauntlets in multiple sections if
  needed to make logic as clear as possible and remove confusing levels of
  context and side effects.
+ Avoid deep if-then-else structures; instead, use case statements.
+ For complex operations, consider creating Bash arrays to represent LIFO
  stacks, one for success and one to roll back changes on failure. The example
  app shows how to apply this.

## 4. Output, Exit, and Return Values {#4-output}
+ All string values intended for machine consumption should be sent to
  `STDOUT`.
+ All error messages and warnings should go to `STDERR`.
+ Use `common.2.source` to import `_cm2...` functions. This provides utilities
  to echo user dialog, warnings, and errors to the terminal in a consistent
  manner.
+ Reserved exit and return codes are:
  + `0` Success
  + `1` General failure
  + `2` Misuse of shell builtins
  + `3 to 125` Custom values
  + `126` Cannot run (permissions)
  + `127` Command not found
  + `128` Bad argument
  + `128+N` Terminated by signal N
  + `255` Exit code out of range

## 5. Syntax {#5-syntax}
### 5.1 Spaces {#5-1-syntax-spaces}
+ Indent lines two spaces per level. Do not use tabs.
+ Prefer to terminate all commands with semicolons to avoid confusion.
+ Limit line width to 80 characters.
+ Break lines with `\` and use a continuation indent of 2 characters.
+ Code in paragraphs. Place an empty line after each paragraph.
+ Place an empty line before and after each function.
+ Remove any trailing spaces.
+ Do not use more than 2 consecutive blank lines between sections.

### 5.2 Variable Declaration and Assignment {#5-2-syntax-vars}
+ Declare all function-scope variables at the top of a function using a single
  `declare` statement.
+ Do not combine declaration and assignment. Instead, assign an initial value
  to a variable as needed before first use.
+ Prefix file- and function-scope variables with an underscore to avoid
  conflicting with other variables in the Bash environment.
+ Use `ALL_UPPER_CASE` names for exported global variables.
+ Use `_camelCase` for file-scope (**file**) variables.
+ Use `_snake_case` for function-scope (**func**) variables.
+ Limit the context of a variable from 0 to 2 levels:
  + Level 0: No context; use for scratch variables like `_msg`.
  + Level 1: Typical context, describing what a variable contains like
    `_user_msg`.
  + Level 2: Use to describe important closure context such as that provided
    by a loop or function, e.g. `_loop1_user_msg`.
  + Level 3+: Avoid three or more levels of context except in extreme cases.
+ The atoms of the a name should be nouns and, rarely, adjectives or adverbs.
+  Avoid verbs and plural nouns. For example, instead of `watches`, use
   `watch_count` or `watch_idx` or `watch_list`, all of which are far more
   descriptive and useful.
+ The final atom of a variable should indicate the intended variable type, as
  described in the table below:

| Type    | Scope | Indicator | Example        | Indicator meaning |
|---------|-------|-----------|----------------|-------------------|
| String  | func  | `_str`    | `_user_str`    | Generic           |
| "       | "     | `_name`   | `_user_name`   | Single name       |
| "       | "     | `_line`   | `_row_line`    | Delimited string  |
| "       | file  | `Str`     | `_userStr`     |                   |
| "       | "     | `Name`    | `_userName`    |                   |
| "       | "     | `Line`    | `_rowLine`     |                   |
|         |       |           |                |                   |
| Number  | func  | `_num`    | `_spec_num`    | Generic           |
| "       | "     | `_ratio`  | `_time_ratio`  | A ratio           |
| "       | file  | `Num`     | `_specNum`     |                   |
| "       | "     | `Ratio`   | `_timeRatio`   |                   |
|         |       |           |                |                   |
| Integer | func  | `_int`    | `_spec_int`    | Generic           |
| "       | "     | `_count`  | `_item_count`  | A count of items  |
| "       | "     | `_idx`    | `_loop_idx`    | A loop index      |
| "       | file  | `Int`     | `_specInt`     |                   |
| "       | "     | `Count`   | `_itemCount`   |                   |
| "       | "     | `Idx`     | `_loopIdx`     |                   |
|         |       |           |                |                   |
| Boolean | func  | `is_`     | `_is_local`    | Generic           |
| "       | "     | `has_`    | `_has_x11`     | Something has     |
| "       | "     | `do_`     | `_do_x11`      | Indicates to do   |
| "       | file  | `is`      | `_isLocal`     |                   |
| "       | "     | `has`     | `_hasX11`      |                   |
| "       | "     | `do`      | `_doX11`       |                   |
|         |       |           |                |                   |
| Array   | func  | `_list`   | `_item_list`   | Simple list       |
| "       | "     | `_table`  | `_line_table`  | List of lines     |
| "       | file  | `List`    | `_itemList`    |                   |
| "       | "     | `Table`   | `_lineTable`   |                   |
|         |       |           |                |                   |
| Map     | func  | `_map`    | `_lookup_map`  | Simple map        |
| "       | "     | `_matrix` | `_part_matrix` | Map of lines      |
| "       | file  | `Map`     | `_lookupMap`   |                   |
| "       | "     | `Matrix`  | `_partMatrix`  |                   |

### 5.3 Function Declaration {#5-3-syntax-functions}
Please use the template below for function declarations. Functions are usually
file-scoped, and therefore should usually be named like
`_<verb><Adjective><Noun>Fn`, with the `Fn` suffix identifying the symbol as a
function. The Adjective is optional. The matched braces make it easy to quickly
move the cursor to the beginning or end of the function with many editors. The
function declaration has a space between the name and `()` to differentiate it
from a function call.

```bash
## BEGIN _verbNounFn {
# Summary   : <function use definition>
# Purpose   : <describe what this does>
# Example   : <show example calls>
# Arguments : <list arguments>
# Globals   : <list globals used here>
# Outputs   : <list stderr, stdout>
# Returns   : <specify return values or none>
#
_verbNounFn () {
  # Put code here
  true;
}
## . END _verbNounFn }
```

## 6. Comments {#6-comments}
### 6.1 Single-Line Comments {#6-1-comments-single}
+ Write and annotate your code in paragraphs.
+ Place comments immediately before the code block they describe.
+ Avoid noise and let the variable names and code speak for themselves.
+ Construct comments using verb-noun structure. Prefer to use present-tense,
  imperative verbs as used in Git logs. For example, use 'Run' instead 'runs' or
  'running...'. Use 'get' instead 'getting' or 'will get' or 'gets'.
+ Avoid per-line comments or those placed at the end of lines except in the rare
  case where emphasizing unusual behavior is important.
+ Capitalize the first letter of each comment.
+ If the comment is a single sentence, do not end it with a period.

The following code illustrates these principles:

```bash
# Return if the user is not root
if _user_id="$(id -u)"; then
  if [ "${_user_id}" != '0' ]; then
    _cm2WarnStr 'User is not root.';
    return 1;
  fi
else
  # Get exit code from 'id -u' and output error string
  _ret_int="$?";
  _cm2WarnStr "${_user_id}";
  return "${_ret_int}";
fi
```

### 6.2 Multi-Line Comments {#6-2-comments-multi}
+ If the comment is multi-sentence, put a period at the end of each.
+ Indent the lines after the first by 2 spaces.
+ A single blank comment line is encouraged to aid readability.

The following code illustrates these principles:

```bash
# Skip user if not root.
#   All operations below this line require the root user
#   and would fail if this were not enforced.
#
if _user_id="$(id -u)"; then
  # Put code here
  true;
fi
```

### 6.3 TODO Comments {#6-3-comments-todo}
```bash
## TODO <date> <user> <loglevel>: <comment>

# Example:
## TODO 2026-06-21 mmikowski warn: Consider removing after smoke tests
```

Use syslog values for `<loglevel>`. Meanings are shown below:

| # | String | Description                                    |
|---|--------|------------------------------------------------|
| 0 | emerg  | Alert error where system will become unusable  |
| 1 | alert  | Critical error where action must be taken now  |
| 2 | crit   | Errors that can result in data loss            |
| 3 | err    | Error conditions for ticketing or review       |
| 4 | warn   | Conditions that could become errors if ignored |
| 5 | notice | Normal but significant conditions              |
| 6 | info   | Normal condition confirmations                 |
| 7 | debug  | Verbose debugging confirmations                |

### 6.4 Block Comments {#6-4-comments-block}
+ Use block comments for large groups where it is useful to know the beginning
  and end of a grouping of code.
+ Examples include functions, loops, and long paragraphs.
+ Section [4.3 Function Declaration](#4-3-syntax-functions) shows a file-scoped
  block.
+ The example below shows how to write file- and function-scoped block comments:

```bash
## BEGIN _mySelfFn {
_mySelfFn () {
  ## Begin Function-scope comment {
  # ... add code here ...
  true;
  ## . End Function-scope comment }

  ## Begin Loop through user lines {
  # ... add loop here ...
  ## . End Loop through user lines }
}
## . END _mySelfFn }

## BEGIN File-scope comment {
declare _fooBarStr _userIdx _userId;
# ... more code here
## . END File-scope comment }
```

## END

[_0090]: https://google.github.io/styleguide/shellguide.html

