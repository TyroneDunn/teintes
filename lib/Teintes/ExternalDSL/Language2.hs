module Teintes.ExternalDSL.Language2 where

import Control.Applicative
import Teintes.ExternalDSL.Parser
    (Parser, alphanum, integer, letter, lineSeparator, symbol, token, parse)
import qualified Teintes.ExternalDSL.Parser as P (keyword)


import Control.Monad.Free ( Free(..) )
import Data.List.NonEmpty ( NonEmpty(..), (<|) )
import Teintes.CoreV2.Impure ( Component(..) )
import Teintes.InternalDSLV2.Interpreter ( runTeintesL )
import Teintes.InternalDSLV2.QueryLanguage
import Teintes.InternalDSLV2.SystemLanguage ( TeintesL )

import qualified Teintes.CoreV2.Pure as Pure ( PureTone(..) )
import qualified Teintes.CoreV2.Impure as Impure ( ImpureTone(..) )


{- Language Spec Esquisse
Program        -> Stmts
Stmts          -> Stmt NewLine Stmts | Stmt
Stmt           -> Cmd | Decl

Cmd            -> Remove
                | View
                | InsertCmp
                | RemoveCmp

View           -> view (Id | all (prints a report of the project) | pure tones | impure tones)
Remove         -> rm Id
InsertCmp      -> Proportion Id +> Id  -- TODO - revise operators, these are used in Haskell...
RemoveCmp      -> Id <* Id             --        <* applicative op
? EditPigment  -- TODO - define cmd

Decl          -> ImpureColour | PureColour
PureColour    -> Name Code Mftr Ser
ImpureColour  -> Id = Proportion Id Component  -- replace w/ Components
-- Components -> ...
Component     -> : Proportion Id Component | ɛ

Id            -> Letter Alphanum+ \ Keywords
Proportion    -> Integer
Keywords      -> { all, rm, view ... }

NewLine       -> ...
Integer       -> ...
Letter        -> ...
Alphanum      -> ...
WhiteSpace    -> ...

-}

{- Key Semantic Considerations

Persistent Data
We want to be able to reference the same data in different sessions
We would then need to have some environment config, else there would only be one
store and projects would share the same data, which is not desirable.


Symbols
Cmds reference symbols
Before commands are executed, symbols are verified for existence and type
correctness using Symbol Table
Symbols are unique to project environment

Q: How is the symbol table persisted?
Ultimately we need a copy on disk
For the MVP, we can interact with file for every transaction. Optimise later.


Q: How do we keep symbols and data in sync?
A: This application logic should be handled by internal lang scripts:
   On create resource
     Ensure symbol not in use >> Create resource >> Create symbol


Note: The eDSL will have slightly different syntax due to being embedded
in Haskell, e.g. no binding syntax to store pure tones, however the language
semantics will be equivalent as they share the same core.

-}


{- TODO
Define symbol logic into internal DSL.
data SymbolsStoreControlF next
  = StoreSymbol ID Symbol (Result () -> next)
  | RemoveSymbol ID (Result () -> next)
  | LookupSymbol ID (Symbol -> next)
  | LookupSymbolType ID (SymbolType -> next)
  | CheckSymbolExists ID (Validation [Error] Bool -> next)


Define environment config syntax Cmds
  new project
  using project

Determine error handling strategy
Make parser inputs generic
Define AST interpreter
  Might be able to leverage Free Interpreter if we translate Program into
  Free Effect Lang script
-}


-- ∑
data Terminal = Identifier String 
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
tokenize :: Parser [Terminal]
tokenize = many terminal

terminal :: Parser Terminal
terminal =    keyword
          <|> operator
          <|> identifierToken
          <|> proportionToken
          <|> Teintes.ExternalDSL.Language2.lineSeparator

keyword :: Parser Terminal
keyword =    allKeywordToken
         <|> newKeywordToken
         <|> removeKeywordToken
         <|> viewKeywordToken

allKeywordToken :: Parser Terminal
allKeywordToken = const AllKeyword <$> P.keyword "all"

newKeywordToken :: Parser Terminal
newKeywordToken = const NewKeyword <$> P.keyword "new"

removeKeywordToken :: Parser Terminal
removeKeywordToken = const RemoveKeyword <$> P.keyword "rm"

viewKeywordToken :: Parser Terminal
viewKeywordToken = const ViewKeyword <$> P.keyword "view"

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

-- TODO - Fix trailing new lines not parsing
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
              

toNonEmpty :: Cmps -> NonEmpty Component
toNonEmpty (Cmps (Cmp p i) cs) = (Component p i) <| toNonEmpty cs
toNonEmpty (SingleCmp (Cmp p i)) = (Component p i) :| []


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
  <|> viewAllCmd
  <|> viewCmd
  <|> insCmpCmd
  <|> rmCmpCmd

removeCmd :: Parser' Cmd
removeCmd  = do removeKeyword
                i <- identifier
                pure (Remove i)

viewAllCmd :: Parser' Cmd
viewAllCmd = do viewKeyword
                allKeyword
                pure DisplayAll

viewCmd :: Parser' Cmd
viewCmd    = do viewKeyword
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

viewKeyword :: Parser' Terminal
viewKeyword = satisfies isViewKeyword
  where
    isViewKeyword ViewKeyword = True
    isViewKeyword _           = False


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



-- We can make parser generic on input data too, ie. not only Char but Terminal,
-- etc.
item :: Parser' Terminal
item = P' (\input -> case input of
                       [] -> []
                       (x:xs) -> [(x,xs)])

satisfies :: (Terminal -> Bool) -> Parser' Terminal
satisfies p = do x <- item
                 if p x then return x else empty


---

{-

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
-}


translate :: Program -> TeintesL ()
translate program = translateProgram (Pure ()) program
  where
    translateProgram acc (Program stmts)    = translateStmts acc stmts
    translateStmts   acc (Stmts stmt stmts) = translateStmts (translateStmt acc stmt) stmts
    translateStmts   acc (SingleStmt stmt)  = translateStmt acc stmt
    translateStmt    acc (CmdStmt cmd)      = translateCmd acc cmd
    translateStmt    acc (DeclStmt decl)    = translateDecl acc decl
    translateCmd     acc (Remove id)        = acc >> remove id  -- remove
    translateCmd     acc (Display id)       = acc >> view id  -- view
    translateCmd     acc DisplayAll         = undefined
    translateCmd     acc (InsCmp p i j)     = acc >> insertComponent (Component p i) j
    translateCmd     acc (RmCmp i j)        = acc >> removeComponent i j  -- removeComponent
    translateDecl    acc (PureTone w x y z) = acc >> storePureTone (Pure.PureTone w x y z)  -- storePigment
    translateDecl    acc (ImpureTone id cs) = acc >> storeImpureTone (Impure.ImpureTone id (toNonEmpty cs))


interpret :: String -> IO ()
interpret src = do
    let [(tokens, rem)] = parse tokenize src
    if not (null rem)
    then putStrLn ("Lexical analysis error...\nRemaining input: " ++ rem)
    else case ast tokens of
           [] -> putStrLn "Syntax analysis error"
           [(ast', trem)] ->
             if not (null trem)
             then putStrLn "Syntax analysis error"
             else runTeintesL (translate ast')

-- We need to update the backend to implement these new functions...

-- Symbol Table - Polymorphic ID Subsystem
--   Have single ID symbol table that references data of different types,
--   Pigment, Mixture, etc.
--   All UIs then dont rely on Data Model, instead a simple ID
--   How would this be implemented into the system?
--   TODO - Investigate how type systems/ symbol tables are implemented

-- determineResource :: ID -> Pigment | Mixture | Colour | Nothing ...
--   given an ID return an optional resource value with corresponding ID
--   Easy to implement given a Symbol Table

-- display all
--   determine how this works... How do we report resources?

-- InsCmp
--   add additional add mixture unit function that accepts components seq, not
--   single component
--   ensure 
-- RmCmp
--   add remove mixture unit/component function that filters out a resource
--   (determined by a polymorphic id)

