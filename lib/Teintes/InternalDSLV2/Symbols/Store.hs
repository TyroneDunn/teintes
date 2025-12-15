module Teintes.InternalDSLV2.Symbols.Store

import Teintes.CoreV2.App ( ID, Result )
import Teintes.InternalDSLV2.Symbols.Domain ( Symbol )

data SymbolsStore
  = SymbolsStore { ssLookupSymbol :: LookupSymbol
                 , ssRemoveSymbol :: RemoveSymbol
                 , ssStoreSymbol  :: StoreSymbol
                 , ssSymbolExists :: SymbolExists
                 }

type LookupSymbol :: ID     -> IO (Result Symbol)
type RemoveSymbol :: ID     -> IO (Result ())
type StoreSymbol  :: Symbol -> IO (Result ())
type SymbolExists :: ID     -> IO (Result Bool)
