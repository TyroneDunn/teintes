module ToneMap.Core.Pigments.Interpreter where

import ToneMap.Core.App.AppState
import ToneMap.Core.App.Event
import ToneMap.Core.App.Effect
import ToneMap.Core.App.Interpret
import ToneMap.Core.Pigments.Event
import Common.ID (ID)

{- Note:
The issue with ADT style languages is that they are not composable.
The entire language has to be defined under a single data type. The alternative
is to segment into further data types but this has the cost of having to
manually unwrap each layer - they do not compose into a single type.

Free eDSLs solve this issue at the cost of additional boilerplate.
-}

interpret :: Interpret
interpret state event =
  case event' of
    GetPigmentsRequest   -> interpretGetPigmentsRequest state
    GetPigmentRequest id -> interpretGetPigmentRequest state id
{-  AddPigmentRequest    -> (state,[])
    ModifyPigmentRequest -> (state,[])
    RemovePigmentRequest -> (state,[])  -}
    _ -> (state, [unhandledEvent event])
  where
    PEv event' = event

interpretGetPigmentsRequest :: AppState -> (AppState, [Effect])
interpretGetPigmentsRequest s = (s, [loadPigments])

interpretGetPigmentRequest :: AppState -> ID -> (AppState, [Effect])
interpretGetPigmentRequest s id = (s,[])
{- todo -
validateGetPigmentRequest :: ID -> [ValidationError]
validateGetPigmentRequest = undefined

There are two strategies here:
1. Validate input that has been constructed without rules
2. Ensure only data that is valid can be constructed. (Make invalid states unrepresentable).

Is there a scenario in which we construct 'valid' data and still need to validate?
Can't immediately think of any...
-}
