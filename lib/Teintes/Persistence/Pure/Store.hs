module Teintes.Persistence.Pure.Store where

import Teintes.CoreV2.App ( ID, Result )
import Teintes.CoreV2.Pure ( PureTone )
import Teintes.CoreV2.Pure.Map ( PureTonesMap )

data PureTonesStore
  = PureTonesStore { psGetPureTones   :: GetPureTones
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


{-

   getpuretone  symbol
-> PureTone (getName symbol) (getCode symbol) (getMan symbol) (getSeries symbol)


elsewhere...

NameStore
| symbol (Key) | name value |

CodeStore
| symbol (Key) | code value |

...
Notes:
Different record fields can be accessed/updated in parallel
What of computations?
  Are there batch commands to run on Names, Codes, Components (yes - simplify, collectCommon)
  Querying fields is simpler - doesn't require decomposing and recomposing 

-}
