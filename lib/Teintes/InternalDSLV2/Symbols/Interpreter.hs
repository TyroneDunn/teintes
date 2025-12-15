module Teintes.InternalDSLV2.Symbols.Interpreter where

import Teintes.CoreV2.App ( failure, success )
import Teintes.InternalDSLV2.Symbols.Language
import Teintes.InternalDSLV2.Utils ( symbolsDat )
import Teintes.Persistence.Symbols.FileStore
import Control.Monad.Free ( foldFree )
import Data.Map ( toList )

interpretSymbolsL :: SymbolsL a -> IO a
interpretSymbolsL = foldFree interpretSymbolsF

interpretSymbolsF :: SymbolsF a -> IO a
interpretSymbolsF (LookupSymbol sid next) = do
  es <- fileLookupSymbol symbolsDat sid
  case es of
    Right s  -> return (next (success s))
    Left err -> return (next (failure err))

interpretSymbolsF (LookupSymbolType sid next) = do
  es <- fileLookupSymbol symbolsDat sid
  case es of
    Right (Symbol _ t) -> return (next (success t))
    Left err           -> return (next (failure err))
  
interpretSymbolsF (RemoveSymbol sid next) = do
  res <- fileRemoveSymbol symbolsDat sid
  return (next res)

interpretSymbolsF (StoreSymbol sid s next) = do
  res <- fileStoreSymbol symbolsDat sid s
  return (next res)
  
interpretSymbolsF (SymbolExists sid next) = do
  res <- fileSymbolExists symbolsDat sid
  case res of
    Right exists -> return (next (success exists))
    Left err     -> return (next (failure err))
