module Teintes.InternalDSLV2.Pure.Store
    ( PureTonesStore(..)
    , GetPureTones
    , GetPureTone
    , AddPureTone
    , ModifyPureTone
    , RemovePureTone
    , PureToneExists
    ) where

import Teintes.CoreV2.App ( ID, Result )
import Teintes.CoreV2.Pure ( PureTone )
import Teintes.CoreV2.Pure.Map ( PureTonesMap )

data PureTonesStore = PureTonesStore
    { psGetPureTones   :: GetPureTones
    , psGetPureTone    :: GetPureTone
    , psAddPureTone    :: AddPureTone
    , psModifyPureTone :: ModifyPureTone
    , psRemovePureTone :: RemovePureTone
    , psPureToneExists :: PureToneExists }

type GetPureTones   = IO (Result PureTonesMap)
type GetPureTone    = String -> IO (Result (String, PureTone))
type AddPureTone    = PureTone -> IO (Result ())
type ModifyPureTone = String -> PureTone -> IO (Result ())
type RemovePureTone = String -> IO (Result ())
type PureToneExists = String -> IO (Result Bool)
