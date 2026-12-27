# The inspector

The default group of the baseline has pages for the inspector of Pharo.

## A grammar

- **Rules** lists the rules of the parser, then those of the lexer. The rule that you select is shown as it is written in
  the grammar.
- **Try** has a text that you can change. Choose the rule to begin with and press **Parse**. The tree and the errors
  appear. Select an error to go to its place in the text.

![The page Try, with a tree, a text and two errors](images/try.png)

## A tree

**Tree** shows the nodes beside the source. Select a node, and its text is selected in the source. The tokens that do
not belong there, and the rules that ended with an error, are in red.

## Without the inspector

You can open the same pages in a window of their own:

```smalltalk
(AntlrTrialPresenter on: grammar) open.
(AntlrTreePresenter on: tree) open
```

The group `Core` of the baseline loads the library without these pages.
