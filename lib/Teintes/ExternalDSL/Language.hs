module Teintes.ExternalDSL.Language
    ( mkAST, tokenize, translate ) where

import Control.Applicative ( Alternative, empty, many, some, (<|>) )
import Control.Monad.Free ( Free(..) )
import Data.List.NonEmpty ( NonEmpty(..), (<|) )
import Teintes.CoreV2.Impure ( Component(..) )
import Teintes.ExternalDSL.Parser ( Parser )
import Teintes.InternalDSLV2.QueryLanguage
    ( insertComponent
    , remove
    , removeComponent
    , storeImpureTone
    , storePureTone
    , view )
import Teintes.InternalDSLV2.SystemLanguage ( TeintesL )

import qualified Teintes.CoreV2.Pure as Pure ( PureTone(..) )
import qualified Teintes.CoreV2.Impure as Impure ( ImpureTone(..) )
import qualified Teintes.ExternalDSL.Parser as Parser


-- TODO - Improve lexical and syntax analysis error messages
-- ∑
data Token
    = Identifier String 
    | AllKeyword
    | NewKeyword
    | RemoveKeyword
    | ViewKeyword
    | AssignmentOp  
    | CmpOp  
    | InsertCmpOp 
    | RemoveCmpOp
    | Proportion Int
    | LineSeparator 
    deriving (Eq,Show)


-- Lexical Analysis
tokenize :: Parser [Token]
tokenize = many terminal

terminal :: Parser Token
terminal = keyword
       <|> operator
       <|> identifierToken
       <|> proportionToken
       <|> lineSeparator

keyword :: Parser Token
keyword = allKeywordToken
      <|> newKeywordToken
      <|> removeKeywordToken
      <|> viewKeywordToken

allKeywordToken :: Parser Token
allKeywordToken = AllKeyword <$ Parser.keyword "all"

newKeywordToken :: Parser Token
newKeywordToken = NewKeyword <$ Parser.keyword "new"

removeKeywordToken :: Parser Token
removeKeywordToken = RemoveKeyword <$ Parser.keyword "rm"

viewKeywordToken :: Parser Token
viewKeywordToken = ViewKeyword <$ Parser.keyword "view"

operator :: Parser Token
operator = componentOpToken
       <|> insertComponentOpToken
       <|> removeComponentOpToken

componentOpToken :: Parser Token
componentOpToken = CmpOp <$ Parser.symbol ":"

insertComponentOpToken :: Parser Token
insertComponentOpToken = InsertCmpOp <$ Parser.symbol "+>"

removeComponentOpToken :: Parser Token
removeComponentOpToken = RemoveCmpOp <$ Parser.symbol "<*"

identifierToken :: Parser Token
identifierToken =
    let identifier' = cons <$> Parser.letter <*> many Parser.alphanum
        cons x xs = Identifier (x:xs)
    in  Parser.token identifier'

proportionToken :: Parser Token
proportionToken = Proportion <$> Parser.integer

lineSeparator :: Parser Token
lineSeparator = LineSeparator <$ Parser.lineSeparator


-- Grammar & Syntax Analysis
data Program = Program Stmts

data Stmts   = Stmts Stmt Stmts
             | SingleStmt Stmt

data Stmt    = CmdStmt Cmd
             | DeclStmt Decl

data Cmd     = Remove String
             | DisplayAll
             | Display String
             | InsCmp Int String String
             | RmCmp String String

data Decl    = PureTone String String String String
             | ImpureTone String Cmps

data Cmps    = Cmps Cmp Cmps
             | SingleCmp Cmp

data Cmp     = Cmp Int String


mkAST :: [Token] -> [(Program, [Token])]
mkAST = parse' program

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
  <|> viewAllCmd
  <|> viewCmd
  <|> insCmpCmd
  <|> rmCmpCmd

removeCmd :: Parser' Cmd
removeCmd = do
    removeKeyword
    i <- identifier
    pure (Remove i)

viewAllCmd :: Parser' Cmd
viewAllCmd = do
    viewKeyword
    allKeyword
    pure DisplayAll

viewCmd :: Parser' Cmd
viewCmd = do
    viewKeyword
    i <- identifier
    pure (Display i)

insCmpCmd :: Parser' Cmd
insCmpCmd = do
    p <- proportion
    i <- identifier
    insertCmpOp
    j <- identifier
    pure (InsCmp p i j)

rmCmpCmd :: Parser' Cmd
rmCmpCmd = do
    i <- identifier
    removeCmpOp
    i' <- identifier
    pure (RmCmp i i')

decl :: Parser' Decl
decl = pureTone
   <|> impureTone

pureTone :: Parser' Decl
pureTone = do
    alias <- identifier
    code  <- identifier
    mftr  <- identifier
    ser   <- identifier   
    pure (PureTone alias code mftr ser)

impureTone :: Parser' Decl
impureTone = do
    i  <- identifier
    assignmentOp
    cs <- components
    pure (ImpureTone i cs)

components :: Parser' Cmps
components = do
    p <- proportion
    i <- identifier
    componentOp
    tail <- components
    pure (Cmps (Cmp p i) tail)
    <|>
    SingleCmp <$> component

component :: Parser' Cmp
component = do
    p <- proportion
    i <- identifier
    pure (Cmp p i)

  
allKeyword :: Parser' Token
allKeyword = satisfies isAllKeyword
  where
    isAllKeyword AllKeyword = True
    isAllKeyword _          = False

removeKeyword :: Parser' Token
removeKeyword = satisfies isRemoveKeyword
  where
    isRemoveKeyword RemoveKeyword = True
    isRemoveKeyword _             = False

viewKeyword :: Parser' Token
viewKeyword = satisfies isViewKeyword
  where
    isViewKeyword ViewKeyword = True
    isViewKeyword _           = False

assignmentOp :: Parser' Token
assignmentOp = satisfies isAssignmentOp
  where
    isAssignmentOp AssignmentOp = True
    isAssignmentOp _            = False

componentOp :: Parser' Token
componentOp = satisfies isCmpOp
  where
    isCmpOp CmpOp = True
    isCmpOp _           = False

insertCmpOp :: Parser' Token
insertCmpOp = satisfies isInsertCmpOp
  where
    isInsertCmpOp InsertCmpOp = True
    isInsertCmpOp _                 = False

removeCmpOp :: Parser' Token
removeCmpOp = satisfies isRemoveCmpOp
  where
    isRemoveCmpOp RemoveCmpOp = True
    isRemoveCmpOp _                 = False

identifier :: Parser' String
identifier = do
    x <- item
    if isIdentifier x
    then toString x
    else empty
  where
    isIdentifier (Identifier _) = True
    isIdentifier _              = False
    toString (Identifier i)     = pure i
    toString _                  = empty

proportion :: Parser' Int
proportion = do
    x <- item
    if isProportion x
    then toInt x
    else empty
  where
    isProportion (Proportion _) = True
    isProportion _              = False
    toInt (Proportion i)        = pure i
    toInt _                     = empty

lineSeparator' :: Parser' Token
lineSeparator' = satisfies isLineSeparator
  where
    isLineSeparator LineSeparator = True
    isLineSeparator _             = False



---
-- TODO - Define generic parser with parameterised input and output
newtype Parser' a = P' ([Token] -> [(a,[Token])])

parse' :: Parser' a -> [Token] -> [(a,[Token])]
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


item :: Parser' Token
item = P' (\input -> case input of
                       [] -> []
                       (x:xs) -> [(x,xs)])

satisfies :: (Token -> Bool) -> Parser' Token
satisfies p = do x <- item
                 if p x then return x else empty


---

translate :: Program -> TeintesL ()
translate program = translateProgram (Pure ()) program
  where
    translateProgram acc (Program stmts) =
      translateStmts acc stmts

    translateStmts acc (Stmts stmt stmts) =
      translateStmts (translateStmt acc stmt) stmts

    translateStmts acc (SingleStmt stmt) =
      translateStmt acc stmt

    translateStmt acc (CmdStmt cmd) =
      translateCmd acc cmd

    translateStmt acc (DeclStmt decl) =
      translateDecl acc decl

    translateCmd acc (Remove id) =
      acc >> remove id

    translateCmd acc (Display id) =
      acc >> view id

    translateCmd acc DisplayAll =
      undefined -- TODO - Implement

    translateCmd acc (InsCmp p i j) =
      acc >> insertComponent (Component p i) j

    translateCmd acc (RmCmp i j) =
      acc >> removeComponent i j

    translateDecl acc (PureTone w x y z) =
      acc >> storePureTone (Pure.PureTone w x y z)

    translateDecl    acc (ImpureTone iid cs) =
      acc >> storeImpureTone (Impure.ImpureTone iid (toNonEmpty cs))

    toNonEmpty :: Cmps -> NonEmpty Component
    toNonEmpty (Cmps (Cmp p i) cs)   = (Component p i) <| toNonEmpty cs
    toNonEmpty (SingleCmp (Cmp p i)) = (Component p i) :| []
