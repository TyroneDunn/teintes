module ToneMap.Core.Pigments.Interpreter where

import ToneMap.Core.App.Event
import ToneMap.Core.App.Effect
import ToneMap.Core.App.Model
import ToneMap.Core.Pigments.Language.Event
import Common.ID (ID)

{- Note:
The issue with ADT style languages is that they are not composable.
The entire language has to be defined under a single data type. The alternative
is to segment into further data types but this has the cost of having to
manually unwrap each layer - they do not compose into a single type.

Free eDSLs solve this issue at the cost of additional boilerplate.

Update:
So this previous assumption is not correct.
The problem that Free eDSLs solve, this the chaining of command results to
new command inputs. Currently our Effects are singular, and we rely on the
interpreter of effects to handle app logic like mapping effect results to the
correct subsequent event. This relies on trust.
Instead, if the Effect eDSL was modelled using a Free eDSL, then we could
describe compution in a free manner and have the interpreter recursively
run the desired effects.
ADT eDSLs are not entirely useless, for atomic actions they are a suitable
solution. But for granular, dependent and more description computation
definitions, Free eDSLs shine.
-}

interpret :: Model -> PigmentsEvent -> (Model, AppEffectL ())
interpret state event =
  case event of
    GetPigmentsRequest    -> interpretGetPigmentsRequest state
    GetPigmentRequest pid -> interpretGetPigmentRequest state pid
{-  AddPigmentRequest    -> (state,[])
    ModifyPigmentRequest -> (state,[])
    RemovePigmentRequest -> (state,[])
    _ -> (state, [unhandledEvent (PEv event)])  -}

interpretGetPigmentsRequest :: Model -> (Model, AppEffectL ())
interpretGetPigmentsRequest s = (s, unhandledEvent)

interpretGetPigmentRequest :: Model -> ID -> (Model, AppEffectL ())
interpretGetPigmentRequest s pid = (s, handleGetPigmentScript pid)

handleGetPigmentScript :: ID -> AppEffectL ()
handleGetPigmentScript pid = do
  ep <- loadPigment pid
  case ep of
    Left  err -> throwError err
    Right p   -> render (show p)

{- todo -
validateGetPigmentRequest :: ID -> [ValidationError]
validateGetPigmentRequest = undefined

There are two strategies here:
1. Validate input that has been constructed without rules
2. Ensure only data that is valid can be constructed. (Make invalid states unrepresentable).

Is there a scenario in which we construct 'valid' data and still need to validate?
Can't immediately think of any...

Solution: Make Invalid States Unrepresentable
This eliminates the need for any validation in the core logic.
-}
