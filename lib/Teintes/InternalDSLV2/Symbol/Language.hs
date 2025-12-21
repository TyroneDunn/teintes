module Teintes.InternalDSLV2.Symbol.Language
    ( SymbolL
    , SymbolF(..)
    , assertSymbolExists
    , lookupSymbol
    , lookupSymbolType
    , removeSymbol
    , storeSymbol
    , symbolAvailable
    , symbolExists
    ) where

import Teintes.CoreV2.App ( Error, ID, Result )
import Teintes.CoreV2.Symbol.Domain ( Symbol, SymbolType )
import Control.Monad.Free ( Free(..) )


type SymbolL = Free SymbolF

data SymbolF next
    = AssertSymbolExists String (Result () -> next)
    | LookupSymbol       String (Result Symbol -> next)
    | LookupSymbolType   String (Result SymbolType -> next)
    | RemoveSymbol       String (Result () -> next)
    | StoreSymbol        Symbol (Result () -> next)
    | SymbolAvailable    String (Result () -> next)
    | SymbolExists       String (Result Bool -> next)

instance Functor SymbolF where
    fmap g (AssertSymbolExists name next) = AssertSymbolExists name (g . next)
    fmap g (LookupSymbol       name next) = LookupSymbol       name (g . next)
    fmap g (LookupSymbolType   name next) = LookupSymbolType   name (g . next)
    fmap g (RemoveSymbol       name next) = RemoveSymbol       name (g . next)
    fmap g (StoreSymbol        s    next) = StoreSymbol        s    (g . next)
    fmap g (SymbolAvailable    name next) = SymbolAvailable    name (g . next)
    fmap g (SymbolExists       name next) = SymbolExists       name (g . next)


assertSymbolExists :: String -> SymbolL (Result ())
assertSymbolExists name = Free (AssertSymbolExists name Pure)

lookupSymbol :: String -> SymbolL (Result Symbol)
lookupSymbol name = Free (LookupSymbol name Pure)

lookupSymbolType :: String -> SymbolL (Result SymbolType)
lookupSymbolType name = Free (LookupSymbolType name Pure)

removeSymbol :: String -> SymbolL (Result ())
removeSymbol name = Free (RemoveSymbol name Pure)

storeSymbol :: Symbol -> SymbolL (Result ())
storeSymbol s = Free (StoreSymbol s Pure)

symbolAvailable :: String -> SymbolL (Result ())
symbolAvailable s = Free (SymbolAvailable s Pure)

symbolExists :: String -> SymbolL (Result Bool)
symbolExists name = Free (SymbolExists name Pure)
