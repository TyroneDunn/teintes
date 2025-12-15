module Teintes.InternalDSLV2.Symbols where

import Teintes.CoreV2.App ( ID )

data Symbol     = Symbol ID SymbolType
data SymbolType = Pure | Impure
