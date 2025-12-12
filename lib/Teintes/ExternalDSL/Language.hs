module Teintes.ExternalDSL.Language where

import Control.Applicative
import Teintes.ExternalDSL.Parser (Parser, alphanum, integer, letter, lineSeparator, symbol, token,    parse)



-- Terminals
-- Lexer generates Terminal token sequence

{-
Can we bypass the Distinct terminal data types? and instead simply rely on the Terminal union data type
They are only defined to be used as params in the Grammar
Perhaps we replace them with simpler primitive data types
-}

data Identifier        = Identifier String
  deriving (Eq,Show)
data NewKeyword        = NewKeyword
  deriving (Eq,Show)
data ShowKeyword       = ShowKeyword
  deriving (Eq,Show)
data RemoveKeyword     = RemoveKeyword
  deriving (Eq,Show)
data ComponentOp       = ComponentOp
  deriving (Eq,Show)
data InsertComponentOp = InsertComponentOp
  deriving (Eq,Show)
data RemoveComponentOp = RemoveComponentOp
  deriving (Eq,Show)
data Proportion        = Proportion Int
  deriving (Eq,Show)
data LineSeparator     = LineSeparator
  deriving (Eq,Show)

data Terminal = TrmId  Identifier 
              | TrmNK  NewKeyword
              | TrmSK  ShowKeyword
              | TrmRK  RemoveKeyword
              | TrmCO  ComponentOp
              | TrmICO InsertComponentOp
              | TrmRCO RemoveComponentOp
              | TrmP   Proportion Int
              | TrmLS  LineSeparator
  deriving (Eq,Show)

terminals :: Parser [Terminal]
terminals = many terminal

terminal :: Parser Terminal
terminal = do
      keyword
  -- <|> operator
  -- <|> identifier
  -- <|> proportion
  <|> Teintes.ExternalDSL.Language.lineSeparator


keyword :: Parser Terminal
keyword = do
      newKeyword
  -- <|> showKeyword
  -- <|> removeKeyword

newKeyword :: Parser Terminal
newKeyword = token newKeyword'
  where newKeyword' = const (TrmNK NewKeyword) <$> (symbol "new")

{-
removeKeyword :: Parser Token
removeKeyword = removeKeyword'
  where
    removeKeyword' = cons <$> (symbol "rm")
    cons _ = RemoveKeyword

showKeyword :: Parser Token
showKeyword = (\_ -> ShowKeyword) <$> (symbol "show")
-}

lineSeparator :: Parser Terminal
lineSeparator = const (TrmLS LineSeparator) <$> Teintes.ExternalDSL.Parser.lineSeparator




-- Non Terminals / Grammar
-- Parser ought to generate Lang AST
data Program = Program Stmts
  deriving (Eq,Show)
data Stmts   = Stmts Stmt Stmts
             | Stmts' Stmt
  deriving (Eq,Show)
data Stmt    = CmdStmt Cmd
  deriving (Eq,Show)
data Cmd     = CmdRm Remove | CmdShow Display
  deriving (Eq,Show)
data Remove  = Remove Identifier
  deriving (Eq,Show)
data Display = Display Identifier
  deriving (Eq,Show)


ast :: [Terminal] -> [(Program,[Terminal])]
ast = parse' program

program :: Parser' Program
program = Program <$> stmts

stmts :: Parser' Stmts
stmts = do
  s <- stmt
  lineSeparator'
  ss <- stmts
  pure (Stmts s ss)
  <|> Stmts' <$> stmt

stmt :: Parser' Stmt
stmt = CmdStmt <$> cmd

-- Will need some primitive like satisfies to make this work...
lineSeparator' :: Parser' Terminal
lineSeparator' = satisfies isTLS
  
isTLS :: Terminal -> Bool
isTLS (TrmLS _) = True
isTLS _         = False


cmd :: Parser' Cmd
cmd = do
    removeKeyword
    i <- identifier
    pure (CmdRm (Remove i))
  <|> do
    displayKeyword
    i <- identifier
    pure (CmdShow (Display i))

removeKeyword :: Parser' Terminal
removeKeyword = satisfies isTrmRK

isTrmRK :: Terminal -> Bool
isTrmRK (TrmRK _) = True
isTrmRK _         = False

displayKeyword :: Parser' Terminal
displayKeyword = satisfies isTrmSK

isTrmSK :: Terminal -> Bool
isTrmSK (TrmSK _) = True
isTrmSK _         = False


identifier :: Parser' Identifier
identifier = do
  x <- item
  if isTrmId x then toId x else empty


isTrmId :: Terminal -> Bool
isTrmId (TrmId _) = True
isTrmId _         = False

toId :: Terminal -> Parser' Identifier
toId (TrmId i) = pure i
toId _         = empty


-- Note: This doesn't seem optimal...




---
newtype Parser' a = P' ([Terminal] -> [(a,[Terminal])])

parse' :: Parser' a -> [Terminal] -> [(a,[Terminal])]
parse' (P' p) input = p input

instance Functor Parser' where
  -- fmap :: (a -> b) -> Parser' a -> Parser' b
  fmap g p = P' (\input -> case parse' p input of
                            []            -> []
                            [(v, output)] -> [(g v, output)])

instance Applicative Parser' where
  -- pure :: a -> Parser' a
  pure x    = P' (\input -> [(x, input)])
  -- (<*>) :: Parser' (a -> b) -> Parser' a -> Parser' b
  pg <*> px = P' (\input -> case parse' pg input of
                             []           -> []
                             [(g,output)] -> parse' (g <$> px) output)

instance Alternative Parser' where
  -- empty :: Parser' a
  empty   = P' (\input -> [])
  -- (<|>) :: Parser' a -> Parser' a -> Parser' a
  p <|> q = P' (\input -> case parse' p input of
                           []           -> parse' q input
                           [(v,output)] -> [(v,output)])

instance Monad Parser' where
  -- (>>=) :: Parser' a -> (a -> Parser' b) -> Parser' b
  px >>= f = P' (\input -> case parse' px input of
                            []           -> []
                            [(x,output)] -> parse' (f x) output)



-- We can make parser generic on input data too, ie. not only Char but Terminal, etc.
item :: Parser' Terminal
item = P' (\input -> case input of
                       [] -> []
                       (x:xs) -> [(x,xs)])

satisfies :: (Terminal -> Bool) -> Parser' Terminal
satisfies p = do x <- item
                 if p x then return x else empty
