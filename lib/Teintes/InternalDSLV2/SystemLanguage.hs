{-# LANGUAGE GADTs #-}
module Teintes.InternalDSLV2.SystemLanguage where

import Control.Monad.Free ( Free(..) )
import Teintes.CoreV2.App ( Error(..), ID, Result )
import Teintes.CoreV2.Impure ( ImpureTone, Component ) 
import Teintes.CoreV2.Impure.Map ( ImpureTonesMap )
import Teintes.CoreV2.Pure ( PureTone )
import Teintes.CoreV2.Pure.Map ( PureTonesMap )
import Teintes.InternalDSLV2.Impure.Language ( ImpureToneL )
import Teintes.InternalDSLV2.Pure.Language ( PureToneL )
import Teintes.InternalDSLV2.Symbol.Domain ( Symbol, SymbolType )
import Teintes.InternalDSLV2.Symbol.Language ( SymbolL )

import qualified Teintes.InternalDSLV2.Impure.Language as ImpureToneL
import qualified Teintes.InternalDSLV2.Pure.Language as PureToneL
import qualified Teintes.InternalDSLV2.Symbol.Language as SymbolL


type TeintesL = Free TeintesF

data TeintesF next
    = IsDependee ID    (Result Bool -> next)
    | LogError Error (() -> next)
    | forall a. EvalImpureToneL (ImpureToneL a) (a -> next)
    | forall a. EvalPureToneL   (PureToneL a)   (a -> next)
    | forall a. EvalSymbolL     (SymbolL a)     (a -> next)

instance Functor TeintesF where
    fmap g (IsDependee x next) = IsDependee x (g . next)
    fmap g (LogError   e next) = LogError   e (g . next)
    fmap g (EvalImpureToneL script next) = EvalImpureToneL script (g . next)
    fmap g (EvalPureToneL   script next) = EvalPureToneL   script (g . next)
    fmap g (EvalSymbolL     script next) = EvalSymbolL     script (g . next)


-- Teintes Language
isDependee :: ID -> TeintesL (Result Bool)
isDependee x = Free (IsDependee x Pure)

logError :: Error -> TeintesL ()
logError err = Free (LogError err Pure)

invalidInput :: String -> TeintesL ()
invalidInput msg = logError (InvalidInput msg)

evalImpureToneL :: ImpureToneL a -> TeintesL a
evalImpureToneL script = Free (EvalImpureToneL script Pure)

evalPureToneL :: PureToneL a -> TeintesL a
evalPureToneL script = Free (EvalPureToneL script Pure)

evalSymbolL :: SymbolL a -> TeintesL a
evalSymbolL script = Free (EvalSymbolL script Pure)


-- Impure Tone Language
assertImpureToneExists :: ID -> TeintesL (Result ())
assertImpureToneExists = evalImpureToneL . ImpureToneL.assertImpureToneExists

printImpureTone :: ImpureTone -> TeintesL ()
printImpureTone = evalImpureToneL . ImpureToneL.printImpureTone

printImpureTones :: ImpureTonesMap -> TeintesL ()
printImpureTones = evalImpureToneL . ImpureToneL.printImpureTones

readImpureTone :: ID -> TeintesL (Result ImpureTone)
readImpureTone = evalImpureToneL . ImpureToneL.readImpureTone

readImpureTones :: TeintesL (Result ImpureTonesMap)
readImpureTones = evalImpureToneL ImpureToneL.readImpureTones

removeImpureTone :: String -> TeintesL (Result ())
removeImpureTone = evalImpureToneL . ImpureToneL.removeImpureTone

storeImpureTone :: ImpureTone -> TeintesL (Result ())
storeImpureTone = evalImpureToneL . ImpureToneL.storeImpureTone

takeImpureTone :: ID -> TeintesL (Result ImpureTone)
takeImpureTone = evalImpureToneL . ImpureToneL.takeImpureTone



-- Pure Tone Language
loadPureTone :: ID -> TeintesL (Result PureTone)
loadPureTone = evalPureToneL . PureToneL.loadPureTone

loadPureTones :: TeintesL (Result PureTonesMap)
loadPureTones = evalPureToneL PureToneL.loadPureTones

modifyPureTone :: ID -> PureTone -> TeintesL (Result ())
modifyPureTone pid pureTone =
    evalPureToneL (PureToneL.modifyPureTone pid pureTone)

printPureTone :: PureTone -> TeintesL ()
printPureTone = evalPureToneL . PureToneL.printPureTone

printPureTones :: PureTonesMap -> TeintesL ()
printPureTones = evalPureToneL . PureToneL.printPureTones

pureToneExists :: ID -> TeintesL (Result Bool)
pureToneExists = evalPureToneL . PureToneL.pureToneExists

removePureTone :: String -> TeintesL (Result ())
removePureTone = evalPureToneL . PureToneL.removePureTone

storePureTone :: PureTone -> TeintesL (Result ())
storePureTone = evalPureToneL . PureToneL.storePureTone



-- Symbol Language
assertSymbolExists :: String -> TeintesL (Result ())
assertSymbolExists = evalSymbolL . SymbolL.assertSymbolExists

lookupSymbol :: String -> TeintesL (Result Symbol)
lookupSymbol = evalSymbolL . SymbolL.lookupSymbol

lookupSymbolType :: String -> TeintesL (Result SymbolType)
lookupSymbolType = evalSymbolL . SymbolL.lookupSymbolType

removeSymbol :: String -> TeintesL (Result ())
removeSymbol = evalSymbolL . SymbolL.removeSymbol

storeSymbol :: Symbol -> TeintesL (Result ())
storeSymbol = evalSymbolL . SymbolL.storeSymbol

symbolAvailable :: String -> TeintesL (Result ())
symbolAvailable = evalSymbolL . SymbolL.symbolAvailable

symbolExists :: String -> TeintesL (Result Bool)
symbolExists = evalSymbolL . SymbolL.symbolExists
