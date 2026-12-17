# QuectoC lexical analyser (Project Part I)

A Flex scanner for QuectoC, the small C dialect used in CSC 4343. It reads a program on standard input and prints one record per token.

`scanner.l` started from the in-class Level 5 reference scanner (LEX_INCREMENT) and was extended for Part I with the `else` keyword, the `!=`, `>`, `>=` and `%` operators, hexadecimal integers, and quoted text scanned in its own mode. `build.sh` and `run_tests.sh` are copied unchanged from the same increment.

## Requirements

Linux or WSL with `flex`, `gcc` and `bash`:

```bash
sudo apt install -y flex build-essential
```

Build and run on Linux or WSL rather than plain Windows. Windows reads standard input in text mode and turns CRLF into LF, which changes the results of the CR and CRLF tests.

## Build

```bash
bash build.sh
```

This produces `build/quectoc-lexer` by running:

```bash
flex -o build/lex.yy.c scanner.l
gcc -std=c11 -Wall -Wextra -Werror build/lex.yy.c -o build/quectoc-lexer
```

## Run

```bash
./build/quectoc-lexer < program.qc
printf 'let x = 0x1F;' | ./build/quectoc-lexer
```

- **stdout:** one line per token, `line:column  TOKEN_NAME  lexeme`, then one summary line (`SCAN_OK tokens=N errors=E`, or `SCAN_ERROR …` when there were errors).
- **stderr:** one line per lexical error, `line:column  LEX_ERROR  reason`.
- **Exit status:** 0 when there are no lexical errors, otherwise 1.

## Tests

```bash
bash run_tests.sh
```

`run_tests.sh` rebuilds the scanner and runs it on every test listed in `tests/cases.tsv`. For each test it uses `diff` to compare the observed stdout, stderr and exit status with the expected results in `tests/expected/`, and prints PASS or FAIL (with the differing lines for a failure). It ends with a total and exits with status 1 if any test fails.

Each test is one input file, one line in `tests/cases.tsv` and three expected files:

| File | Contents |
|---|---|
| `tests/<id>.qc` | the input program |
| `tests/cases.tsv` | one line per test: the id, the input path and what the test covers, separated by tabs |
| `tests/expected/<id>.stdout` | the expected token lines and summary line |
| `tests/expected/<id>.stderr` | the expected error lines (an empty file if there are none) |
| `tests/expected/<id>.status` | the expected exit status, `0` or `1`, followed by a newline |

The first line of `cases.tsv` is the header (`id`, `input`, `purpose`), which the runner skips. Separate the fields with tabs, not spaces. The last line must end with a newline too, or the runner never reads it.

Expected results are worked out from the assignment's rules, never copied from the scanner's output.

Each run writes its evidence to `tests/observed/`, overwriting the previous run's files:

- `<id>.stdout`, `<id>.stderr`, `<id>.status`: what the scanner actually produced
- `results.tsv`: PASS or FAIL for each test, with the expected and observed status
- `environment.txt`: the run date, the OS, and the Flex and GCC versions

Create the input and expected files with `printf` or a `cat` heredoc, because editors can change line endings or the final newline. For example:

```bash
printf 'print("abc\r\nx = 1;\r\n' > tests/T10_string_crlf.qc
printf '1\n' > tests/expected/T10_string_crlf.status
```

`.gitattributes` stops Git from converting these files when they are committed or checked out.
