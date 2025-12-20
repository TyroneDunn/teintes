module Teintes.InternalDSLV2.Symbol.Domain
    ( Symbol(..)
    , SymbolType(..)
    ) where


data Symbol = Symbol
    { symbolName :: String
    , symbolType :: SymbolType  -- [SymbolArchetype]
    } deriving (Eq,Read,Show)

data SymbolType       -- Property/Archetype not Type
    = PureToneType    -- PureToneIndex
    | ImpureToneType  -- PureToneIndex
    deriving (Eq,Read,Show)
