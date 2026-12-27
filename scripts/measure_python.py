"""Measures the official Python runtime of ANTLR on one file, to compare with AntlrSpeedReport.

First generate the parser:

    java -jar antlr-4.13.2-complete.jar -Dlanguage=Python3 -o generated SnowflakeLexer.g4 SnowflakeParser.g4

Then measure the time, or the memory. The two do not go together: Python is much slower when it counts its memory.

    python3 scripts/measure_python.py antlr4/runtime/Python3/src generated \\
        SnowflakeLexer SnowflakeParser snowflake_file select.sql time
    python3 scripts/measure_python.py antlr4/runtime/Python3/src generated \\
        SnowflakeLexer SnowflakeParser snowflake_file select.sql memory
"""

import gc
import importlib
import sys
import time
import tracemalloc


def main(runtime, generated, lexer_name, parser_name, rule, path, what):
    sys.path[:0] = [runtime, generated]
    sys.setrecursionlimit(100000)
    from antlr4 import CommonTokenStream, InputStream

    if what == "memory":
        tracemalloc.start()
    begin = time.perf_counter()
    lexer_class = getattr(importlib.import_module(lexer_name), lexer_name)
    parser_class = getattr(importlib.import_module(parser_name), parser_name)
    loading = time.perf_counter() - begin
    with open(path, encoding="utf-8", newline="") as file:
        text = file.read()

    def parse():
        parser = parser_class(CommonTokenStream(lexer_class(InputStream(text))))
        parser.removeErrorListeners()
        return parser, getattr(parser, rule)()

    if what == "time":
        print(f"load {loading * 1000:.0f} ms", flush=True)
        for _ in range(3):
            begin = time.perf_counter()
            parse()
            print(f"parse {(time.perf_counter() - begin) * 1000:.0f} ms", flush=True)
        return

    def used():
        gc.collect()
        return tracemalloc.get_traced_memory()[0] / 1000000

    loaded = used()
    result = parse()
    parsed = used()
    del result
    learnt = used()
    print(f"grammar {loaded:.0f} MB, learnt {learnt - loaded:.0f} MB, tree {parsed - learnt:.0f} MB")


if __name__ == "__main__":
    main(*sys.argv[1:8])
