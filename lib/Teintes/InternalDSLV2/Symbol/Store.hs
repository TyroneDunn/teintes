module Teintes.InternalDSLV2.Symbol.Store
    ( SymbolsStore(..)
    , LookupSymbol
    , RemoveSymbol
    , StoreSymbol
    , SymbolExists
    ) where

import Teintes.CoreV2.App ( Result )
import Teintes.InternalDSLV2.Symbol.Domain ( Symbol )


data SymbolsStore = SymbolsStore
    { symbolsStoreLookupSymbol :: LookupSymbol
    , symbolsStoreRemoveSymbol :: RemoveSymbol
    , symbolsStoreStoreSymbol  :: StoreSymbol
    , symbolsStoreSymbolExists :: SymbolExists
    }

type LookupSymbol = String -> IO (Result Symbol)
type RemoveSymbol = String -> IO (Result ())
type StoreSymbol  = Symbol -> IO (Result ())
type SymbolExists = String -> IO (Result Bool)
