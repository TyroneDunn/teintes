module Teintes.InternalDSLV2.Symbol.Interpreter
    ( runSymbolL ) where

import Control.Monad.Free ( foldFree )
import Data.Map ( toList )
import Teintes.CoreV2.App
    ( Error( ResourceAlreadyExists, ResourceNotFound ), failure, success )
import Teintes.CoreV2.Symbol.Domain ( Symbol(..) )
import Teintes.InternalDSLV2.Symbol.Language ( SymbolL, SymbolF(..) )
import Teintes.Persistence.Symbol.FileStore
    ( fileLookupSymbol
    , fileRemoveSymbol
    , fileStoreSymbol
    , fileSymbolExists )
import Teintes.Persistence.Utils ( symbolsDat )

runSymbolL :: SymbolL a -> IO a
runSymbolL = foldFree runSymbolF

runSymbolF :: SymbolF a -> IO a
runSymbolF (AssertSymbolExists name next) = do
    res <- fileSymbolExists symbolsDat name
    case res of
      Right exists -> if exists
                      then return (next (success ()))
                      else return (next (failure (ResourceNotFound ("Symbol '" ++ name ++ "' not found"))))
      Left err     -> return (next (failure err))

runSymbolF (LookupSymbol name next) = do
    es <- fileLookupSymbol symbolsDat name
    case es of
      Right s  -> return (next (success s))
      Left err -> return (next (failure err))

runSymbolF (LookupSymbolType name next) = do
    es <- fileLookupSymbol symbolsDat name
    case es of
      Right (Symbol _ t) -> return (next (success t))
      Left err           -> return (next (failure err))
  
runSymbolF (RemoveSymbol name next) = do
    res <- fileRemoveSymbol symbolsDat name
    return (next res)

runSymbolF (StoreSymbol s next) = do
    res <- fileStoreSymbol symbolsDat s
    return (next res)
  
runSymbolF (SymbolAvailable name next) = do
    res <- fileSymbolExists symbolsDat name
    case res of
      Right exists -> if not exists
                      then return (next (success ()))
                      else return (next (failure (ResourceAlreadyExists ("Symbol '" ++ name ++ "' already defined"))))
      Left err     -> return (next (failure err))
  
runSymbolF (SymbolExists name next) = do
    res <- fileSymbolExists symbolsDat name
    case res of
      Right exists -> return (next (success exists))
      Left err     -> return (next (failure err))
