# Speed and memory

Two things decide how fast a text is parsed: the grammar, and what the grammar has learnt.

- **The first text is slow, the next ones are fast.** A grammar keeps what it learns when it decides between
  alternatives. Large grammars, such as those of SQL, learn the most.
- **So keep the `AntlrGrammar`.** Load it once, for example in a class variable, and parse all texts with it.

```smalltalk
grammar := AntlrGrammar fromFile: 'grammars-v4/json/JSON.g4' asFileReference.
grammar parse: '[1, 2, 3]'.    "learns"
grammar parse: '[4, 5]'        "uses it"
```

## Beside the Python runtime of ANTLR

These are single files of [grammars-v4](https://github.com/antlr/grammars-v4), chosen because they are large or because
their grammar is hard to predict. Both parsers run on their own virtual machine without compiled extensions. The trees
are the same.

Time in milliseconds. *First* is with a new grammar, *again* is the same text with the same grammar.

| Grammar, file | Tokens | Load, Pharo | First, Pharo | First, Python | Again, Pharo | Again, Python |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| MySQL, `bitrix_queries_cut.sql` | 31622 | 241 | 2313 | 183798 | 67 | 183405 |
| Snowflake, `select.sql` | 3120 | 439 | 1905 | 29939 | 6 | 21707 |
| Elixir, `block.ex` | 4569 | 25 | 3446 | 100556 | 7 | 79029 |
| CSS 3, `bootstrap.css` | 46974 | 18 | 549 | 5971 | 99 | 3273 |
| VHDL, `numeric_std-body.vhd` | 15791 | 26 | 266 | 2123 | 51 | 1790 |
| Modelica, `Joints.mo` | 77002 | 9 | 307 | 1038 | 297 | 1236 |
| SCSS, `bootstrap/_variables.scss` | 8233 | 15 | 456 | — | 21 | — |

Memory in megabytes. *Learnt* is what the grammar keeps after the text.

| Grammar | Grammar, Pharo | Grammar, Python | Learnt, Pharo | Learnt, Python | Tree, Pharo | Tree, Python |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| MySQL | 10 | — | 105 | — | 11 | — |
| Snowflake | 16 | 25 | 90 | 39 | 1 | 2 |
| Elixir | 1 | 2 | 168 | 40 | 1 | 2 |
| CSS 3 | 0 | 2 | 14 | 17 | 16 | 29 |
| VHDL | 0 | 5 | 14 | 6 | 9 | 15 |
| Modelica | 0 | 2 | 2 | 1 | 46 | 72 |
| SCSS | 0 | — | 18 | — | 2 | — |

A dash means that there is no number. The Python file generated for SCSS does not compile, because a token of the
grammar is named `True`. MySQL was not measured, because Python is many times slower while it counts its memory.

Measured on an Apple M5 Max with Pharo 14 and Python 3.13. The numbers say which is faster and by how much, and not what
your computer will show. *Again* is the middle one of five runs in Pharo, and the fastest of one or two in Python.

### Why the difference is so large

Some decisions need the **full context**, the chain of rules that called this one. The runtimes of ANTLR compute these
decisions again each time they meet them. This library [keeps them](design.md). That is why MySQL, Snowflake and
Elixir gain much more than the others, and why they take more memory. Where the full context is rare, as in Modelica, the
two are much closer.

## The memory it takes

What a grammar learnt stays until you free it.

| To free | Send |
| --- | --- |
| all that the parser learnt | `grammar parserAutomaton forget` |
| only the decisions in their full context, most of the memory | `grammar parserAutomaton forgetFullContexts` |

There is no end to the chains of calls that a text can have, so the decisions in their full context have a limit:
`AntlrParserAutomaton class >> maxFullContexts`. A parser that finds more of them forgets these, and starts to learn
them again. For the grammars above, the limit keeps this memory below a gigabyte.

The rest has no limit. It grows fast with the first texts, and then hardly.

## Measure it yourself

`AntlrSpeedReport`, in the group `Conformance` of the baseline, writes one line of a table for a file. Its class
comment has an example. It needs the output of `scripts/ParseExamples.java`, which
[the page about the comparison](conformance.md) explains.

[`scripts/measure_python.py`](../scripts/measure_python.py) measures the Python runtime. The top of the file says how
to generate the parser first.
