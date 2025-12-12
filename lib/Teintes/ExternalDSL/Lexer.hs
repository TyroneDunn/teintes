{-
What is the strategy

Using Parser, tokenize into Language terminals? e.g keyword, identifier, proportion, operator
Then later use token sequence to create AST?

String -> [Tokens] -> AST

I don't know how we will handle errors, in fact I don't even know what questions to ask regarding error handling...


Todo
1. Create Token/Grammar for terminals so that we can create the token sequence
2. Using simple language and token sequence, try create AST


How is the parser expected to take a string and turn it to a Token sequence?
the output of parser is [(a, String)]
The arithmetic parser worked because it reduced output to an Int value.
I am trying to reduce output to a [Token]...
-}


module Teintes.ExternalDSL.Lexer where

import Control.Applicative
import Teintes.ExternalDSL.Parser (Parser, alphanum, integer, letter, lineSeparator, symbol, token,    parse)


data Token = Identifier String
           | NewKeyword
           | ShowKeyword
           | RemoveKeyword
           | ComponentOp
           | InsertComponentOp
           | RemoveComponentOp
           | Proportion Int
           | LineSeparator
  deriving (Eq,Show)


tokens :: Parser [Token]
tokens = many terminal

terminal :: Parser Token
terminal = do
      keyword
  <|> operator
  <|> identifier
  <|> proportion
  <|> Teintes.ExternalDSL.Lexer.lineSeparator


keyword :: Parser Token
keyword = do
      newKeyword
  <|> showKeyword
  <|> removeKeyword

newKeyword :: Parser Token
newKeyword = token newKeyword'
  where
    newKeyword' = cons <$> (symbol "new")
    cons _ = NewKeyword

removeKeyword :: Parser Token
removeKeyword = removeKeyword'
  where
    removeKeyword' = cons <$> (symbol "rm")
    cons _ = RemoveKeyword

showKeyword :: Parser Token
showKeyword = (\_ -> ShowKeyword) <$> (symbol "show")


operator :: Parser Token
operator = do
      componentOp
  <|> insertComponentOp
  <|> removeComponentOp

componentOp :: Parser Token
componentOp = const ComponentOp <$> (symbol ":")

insertComponentOp :: Parser Token
insertComponentOp = const InsertComponentOp <$> (symbol "+>")

removeComponentOp :: Parser Token
removeComponentOp = const RemoveComponentOp <$> (symbol "<*")


identifier :: Parser Token
identifier = token identifier'
  where
    identifier' = cons <$> letter <*> many alphanum
    cons x xs = Identifier (x:xs) 

proportion :: Parser Token
proportion = Proportion <$> integer

lineSeparator :: Parser Token
lineSeparator = const LineSeparator <$> Teintes.ExternalDSL.Parser.lineSeparator
