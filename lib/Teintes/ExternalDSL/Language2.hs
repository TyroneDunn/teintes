module Teintes.ExternalDSL.Language2 where

import Control.Applicative
import Teintes.ExternalDSL.Parser (Parser, alphanum, integer, letter, lineSeparator, symbol, token,    parse)
import qualified Teintes.ExternalDSL.Parser as P (keyword)


{- Language Spec Esquisse
Program        -> Stmts
Stmts          -> Stmt NewLine Stmts | Stmt
Stmt           -> Cmd | Decl

Cmd            -> Remove
                | Show
                | Export
                | Import
                | NewWorkspace     -- purpose of workspace?
                | UsingWorkspace
                | InsertCmp
                | RemoveCmp

Show           -> show (all | Id)
Remove         -> rm Id
InsertCmp      -> Proportion Id +> Id
RemoveCmp      -> Id <* Id

Decl          -> ImpureColour | PureColour
PureColour    -> Alias PgmtCode Mftr Ser
ImpureColour  -> Id = Proportion Id Component
Component     -> : Proportion Id Component | ɛ

Id            -> Letter Alphanum+ \ Keywords
Proportion    -> Integer
Keywords      -> { all, new, rm, show, using ... }

NewLine       -> ...
Integer       -> ...
Letter        -> ...
Alphanum      -> ...
WhiteSpace    -> ...

-}

{- TODO
Determine error handling strategy
Make parser inputs generic
Define AST interpreter
  Might be able to leverage Free Interpreter if we translate Program into Free Effect Lang script
-}


-- ∑
data Terminal = Identifier String 
              | AllKeyword
              | NewKeyword
              | ShowKeyword
              | RemoveKeyword
              | AssignmentOp  
              | CmpOp  
              | InsertCmpOp 
              | RemoveCmpOp
              | Proportion Int
              | LineSeparator 
  deriving (Eq,Show)



-- Lexical Analysis
tokenize :: Parser [Terminal]
tokenize = many terminal

terminal :: Parser Terminal
terminal = do keyword
          <|> operator
          <|> identifierToken
          <|> proportionToken
          <|> Teintes.ExternalDSL.Language2.lineSeparator

keyword :: Parser Terminal
keyword = do allKeywordToken
         <|> newKeywordToken
         <|> removeKeywordToken
         <|> showKeywordToken

allKeywordToken :: Parser Terminal
allKeywordToken = do P.keyword "all"
                     pure AllKeyword

newKeywordToken :: Parser Terminal
newKeywordToken = const NewKeyword <$> P.keyword "new"

removeKeywordToken :: Parser Terminal
removeKeywordToken = const RemoveKeyword <$> P.keyword "rm"

showKeywordToken :: Parser Terminal
showKeywordToken = const ShowKeyword <$> P.keyword "show"

operator :: Parser Terminal
operator = do componentOpToken
          <|> insertComponentOpToken
          <|> removeComponentOpToken

componentOpToken :: Parser Terminal
componentOpToken = const CmpOp <$> (symbol ":")

insertComponentOpToken :: Parser Terminal
insertComponentOpToken = const InsertCmpOp <$> (symbol "+>")

removeComponentOpToken :: Parser Terminal
removeComponentOpToken = const RemoveCmpOp <$> (symbol "<*")

identifierToken :: Parser Terminal
identifierToken = token identifier'
  where
    identifier' = cons <$> letter <*> many alphanum
    cons x xs = Identifier (x:xs) 

proportionToken :: Parser Terminal
proportionToken = Proportion <$> integer

lineSeparator :: Parser Terminal
lineSeparator = const LineSeparator <$> Teintes.ExternalDSL.Parser.lineSeparator



-- Syntax Analysis
data Program = Program Stmts
               deriving (Eq,Show)

data Stmts   = Stmts Stmt Stmts
             | SingleStmt Stmt
               deriving (Eq,Show)

data Stmt    = CmdStmt Cmd
             | DeclStmt Decl
               deriving (Eq,Show)

data Cmd     = Remove String
             | DisplayAll
             | Display String
             | InsCmp Int String String
             | RmCmp String String
               deriving (Eq,Show)

data Decl    = PureTone String String String String
             | ImpureTone String Cmps
               deriving (Eq,Show)

data Cmps    = Cmps Cmp Cmps
             | SingleCmp Cmp
               deriving (Eq,Show)

data Cmp     = Cmp Int String
               deriving (Eq,Show)
              


ast :: [Terminal] -> [(Program, [Terminal])]
ast = parse' program

program :: Parser' Program
program = Program <$> stmts

stmts :: Parser' Stmts
stmts = do head <- stmt
           some lineSeparator'
           tail <- stmts
           many lineSeparator'
           pure (Stmts head tail)
    <|> do s <- stmt
           many lineSeparator'
           pure (SingleStmt s)

stmt :: Parser' Stmt
stmt = CmdStmt  <$> cmd
   <|> DeclStmt <$> decl

cmd :: Parser' Cmd
cmd = removeCmd
  <|> showAllCmd
  <|> showCmd
  <|> insCmpCmd
  <|> rmCmpCmd

removeCmd :: Parser' Cmd
removeCmd  = do removeKeyword
                i <- identifier
                pure (Remove i)

showAllCmd :: Parser' Cmd
showAllCmd = do showKeyword
                allKeyword
                pure DisplayAll

showCmd :: Parser' Cmd
showCmd    = do showKeyword
                i <- identifier
                pure (Display i)

insCmpCmd :: Parser' Cmd
insCmpCmd  = do p <- proportion
                i <- identifier
                insertCmpOp
                j <- identifier
                pure (InsCmp p i j)

rmCmpCmd :: Parser' Cmd
rmCmpCmd   = do i <- identifier
                removeCmpOp
                i' <- identifier
                pure (RmCmp i i')

decl :: Parser' Decl
decl = pureTone
   <|> impureTone

pureTone :: Parser' Decl
pureTone   = do alias <- identifier
                code  <- identifier
                mftr  <- identifier
                ser   <- identifier   
                pure (PureTone alias code mftr ser)

impureTone :: Parser' Decl
impureTone = do i  <- identifier
                assignmentOp
                cs <- components
                pure (ImpureTone i cs)

components :: Parser' Cmps
components = do p <- proportion
                i <- identifier
                componentOp
                tail <- components
                pure (Cmps (Cmp p i) tail)
            <|> SingleCmp <$> component

component :: Parser' Cmp
component  = do p <- proportion
                i <- identifier
                pure (Cmp p i)

  
allKeyword :: Parser' Terminal
allKeyword = satisfies isAllKeyword
  where
    isAllKeyword AllKeyword = True
    isAllKeyword _          = False

removeKeyword :: Parser' Terminal
removeKeyword = satisfies isRemoveKeyword
  where
    isRemoveKeyword RemoveKeyword = True
    isRemoveKeyword _             = False

showKeyword :: Parser' Terminal
showKeyword = satisfies isShowKeyword
  where
    isShowKeyword ShowKeyword = True
    isShowKeyword _           = False


assignmentOp :: Parser' Terminal
assignmentOp = satisfies isAssignmentOp
  where
    isAssignmentOp AssignmentOp = True
    isAssignmentOp _            = False

componentOp :: Parser' Terminal
componentOp = satisfies isCmpOp
  where
    isCmpOp CmpOp = True
    isCmpOp _           = False

insertCmpOp :: Parser' Terminal
insertCmpOp = satisfies isInsertCmpOp
  where
    isInsertCmpOp InsertCmpOp = True
    isInsertCmpOp _                 = False

removeCmpOp :: Parser' Terminal
removeCmpOp = satisfies isRemoveCmpOp
  where
    isRemoveCmpOp RemoveCmpOp = True
    isRemoveCmpOp _                 = False

identifier :: Parser' String
identifier = do
  x <- item
  if isIdentifier x then toString x else empty
  where
    isIdentifier (Identifier _) = True
    isIdentifier _              = False
    toString (Identifier i)     = pure i
    toString _                  = empty

proportion :: Parser' Int
proportion = do
  x <- item
  if isProportion x then toInt x else empty
  where
    isProportion (Proportion _) = True
    isProportion _              = False
    toInt (Proportion i)        = pure i
    toInt _                     = empty

lineSeparator' :: Parser' Terminal
lineSeparator' = satisfies isLineSeparator
  where
    isLineSeparator LineSeparator = True
    isLineSeparator _             = False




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
