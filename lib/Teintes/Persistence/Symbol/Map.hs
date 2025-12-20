module Teintes.Persistence.Symbol.Map
    ( SymbolsMap
    , lookupSymbol
    , insertSymbol
    , deleteSymbol
    , symbolExists
    ) where

import Data.Map ( Map )
import Teintes.CoreV2.App.Result ( Result )
import Teintes.CoreV2.App.Error ( Error(..) )
import Teintes.CoreV2.App.ID ( ID )
import Teintes.InternalDSLV2.Symbol.Domain ( Symbol(..) )

import qualified Data.Map as Map


type SymbolsMap = Map String Symbol

lookupSymbol :: ID -> SymbolsMap -> Result Symbol
lookupSymbol name ss = case Map.lookup name ss of
    Nothing -> Left (ResourceNotFound ("Symbol '" ++ name ++ "' not found"))
    Just p  -> Right p 

insertSymbol :: Symbol -> SymbolsMap -> Result SymbolsMap
insertSymbol s@(Symbol name _) ss =
    if symbolExists name ss
    then Left (ResourceAlreadyExists ("Symbol '" ++ name ++ "' already exists"))
    else Right (Map.insert name s ss)

deleteSymbol :: ID -> SymbolsMap -> Result SymbolsMap
deleteSymbol name ss =
    if symbolExists name ss
    then Right (Map.delete name ss)
    else Left (ResourceNotFound ("Symbol '" ++ name ++ "' not found"))

symbolExists :: ID -> SymbolsMap -> Bool
symbolExists name ss = case Map.lookup name ss of
    Nothing -> False
    Just _  -> True
