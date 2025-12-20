module Teintes.InternalDSLV2.Impure.Store
    ( ImpureTonesStore(..)
    , AddImpureTone
    , GetImpureTone
    , GetImpureTones
    , ImpureToneExists
    , ModifyImpureTone
    , RemoveImpureTone
    , TakeImpureTone
    ) where

import Teintes.CoreV2.App ( Result )
import Teintes.CoreV2.Impure ( ImpureTone )
import Teintes.CoreV2.Impure.Map ( ImpureTonesMap )


data ImpureTonesStore = ImpureTonesStore
    { isAddImpureTone        :: AddImpureTone
    , isGetImpureTone        :: GetImpureTone
    , isGetImpureTones       :: GetImpureTones
    , isImpureToneExists     :: ImpureToneExists   
    , isModifyImpureTone     :: ModifyImpureTone
    , isRemoveImpureTone     :: RemoveImpureTone
    , isTakeImpureTone       :: TakeImpureTone }

type AddImpureTone    = ImpureTone -> IO (Result ())
type GetImpureTone    = String -> IO (Result ImpureTone)
type GetImpureTones   = IO (Result ImpureTonesMap)
type ImpureToneExists = String -> IO (Result Bool)
type ModifyImpureTone = String -> ImpureTone -> IO (Result ())
type RemoveImpureTone = String -> IO (Result ())
type TakeImpureTone   = String -> IO (Result ImpureTone)
