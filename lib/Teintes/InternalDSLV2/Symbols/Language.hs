module Teintes.InternalDSLV2.Symbols.Language where

import Teintes.CoreV2.App ( Error, ID, Result )
import Teintes.InternalDSLV2.Symbols.Domain ( Symbol, SymbolType )
import Control.Monad.Free ( Free(..) )

type SymbolsL = Free SymbolsF

data SymbolsF next
  = LookupSymbol     ID     (Result Symbol -> next)
  | LookupSymbolType ID     (Result SymbolType -> next)
  | RemoveSymbol     ID     (Result () -> next)
  | StoreSymbol      Symbol (Result () -> next)
  | SymbolExists     ID     (Result Bool -> next)

instance Functor SymbolsF where
  fmap g (LookupSymbol     sid next) = LookupSymbol     sid (g . next)
  fmap g (LookupSymbolType sid next) = LookupSymbolType sid (g . next)
  fmap g (RemoveSymbol     sid next) = RemoveSymbol     sid (g . next)
  fmap g (StoreSymbol      s   next) = StoreSymbol      s   (g . next)
  fmap g (SymbolExists     sid next) = SymbolExists     sid (g . next)

lookupSymbol :: ID -> SymbolsL (Result Symbol)
lookupSymbol sid = Free (LookupSymbol sid Pure)

lookupSymbolType :: ID -> SymbolsL (Result SymbolType)
lookupSymbolType sid = Free (LookupSymbolType sid Pure)

removeSymbol :: ID -> SymbolsL (Result ())
removeSymbol sid = Free (RemoveSymbol sid Pure)

storeSymbol :: Symbol -> SymbolsL (Result ())
storeSymbol s = Free (Symbol s Pure)

symbolExists :: ID -> SymbolsL (Result Bool)
symbolExists sid = Free (SymbolExists sid Pure)
