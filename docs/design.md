# How it works

## From a grammar to a tree

1. **Read.** `AntlrGrammarParser` turns the text of a grammar into a tree of nodes, one for each rule, alternative and
   element.
2. **Compile.** `AntlrGrammarLoader` adds the imported grammars and finds the lexer. The compilers check the rules, change
   the left-recursive ones into loops, and build a **network** for the lexer and one for the parser. A network is a graph:
   states, and transitions that need a token or a character, or that call a rule. ANTLR calls it an ATN. Ours has the
   same states with the same numbers as the one of the official tool.
3. **Cut the text into tokens.** `AntlrLexer` follows all rules of a mode at the same time, and takes the longest match.
4. **Parse.** `AntlrParser` runs the **steps** of a rule. They do what the code that the official tool generates does. At
   a choice, one token is often enough. If not, `AntlrPredictor` decides.

## How a choice is predicted

This is adaptive LL(*), from the paper
[Adaptive LL(*) Parsing: The Power of Dynamic Analysis](https://www.antlr.org/papers/allstar-techreport.pdf) by Terence
Parr, Sam Harwell and Kathleen Fisher.

The predictor follows all alternatives at the same time, token by token, until one is left. What it sees becomes a state,
and it keeps the state. The next time, it goes from state to state without any other work.

At first it does not look at the rules that called this one. If this leaves a conflict, it starts again with the **full
context**: the exact chain of calls. If the text is ambiguous even then, the first alternative wins.

## Where it differs from the runtimes of ANTLR

The design follows the paper, and no source of a runtime was copied. These parts give the same trees and errors in
another way.

- **Results with the full context are kept.** The runtimes of ANTLR compute them again each time. Here a decision keeps
  them for the calls that it looked at: first the last call, then the last two, then four, and so on, until these are
  enough to decide. A result that depends on a predicate of the user is not kept.
- **Paths are joined before they enter a rule, and not after.** When many paths reach the same rule, the rule is followed
  once. There is one exception. At the loop of a left-recursive rule, the calls behind a path decide where it goes on. So
  only paths that decide the same there are joined, and the result is the same as if each path was followed alone.
- **Paths are followed one by one where their order matters.** Joined paths do not give the order of ANTLR. Before the
  first token of a decision, this order can change the result when there are predicates. There, `AntlrOrderedSimulation`
  follows each path alone, in the order of ANTLR.
- **What was read before does not change a result.** Two states of a prediction can differ only in this: which paths have
  left the rule of the decision. ANTLR takes them for one state and keeps the one it made first. After an error, this can
  decide which alternative is taken. So with ANTLR, the tree of a text with an error can depend on the texts before it.
  Here both states are kept, and each parser uses the one that it met first itself. A text always gives the result of a
  new parser of ANTLR.
- **The lexer groups characters.** Characters that no rule tells apart share a class. A state has one place for each
  class, and not one for each character.
- **There are no generated classes.** The steps of a rule are objects.

What a grammar learnt is in its two automata. The memory is never freed on its own, except that a parser forgets what it
kept for full contexts when there are too many. `grammar parserAutomaton forget` frees what the parser learnt.
[Speed and memory](performance.md) has more about it.

## Packages

| Package | What it has |
| --- | --- |
| `ANTLR-Network` | states, transitions, actions of the lexer, sets of characters |
| `ANTLR-Grammar` | reads and compiles grammars |
| `ANTLR-Runtime` | `AntlrGrammar`, lexer, parser, prediction, trees, visitors, errors, embedded code |
| `ANTLR-Inspector` | the pages for the inspector |
| `ANTLR-Conformance` | the comparison with the official tool |
| `ANTLR-Tests` | the tests |

The baseline has the groups `default`, `Core` (without the inspector), `Conformance` and `Tests`.
