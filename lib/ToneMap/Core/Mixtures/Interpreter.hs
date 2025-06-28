module ToneMap.Core.Mixtures.Interpreter where

import ToneMap.Core.App.AppState
import ToneMap.Core.App.Event
import ToneMap.Core.App.Effect
import ToneMap.Core.App.Interpret
import ToneMap.Core.App.Effects (unhandledEvent)

interpret :: Interpret
interpret state e =
  case eDesc of
    "Get Mixtures" -> interpretGetMixtures state ePl
    _ -> (state, [unhandledEvent e])
  where
    Event _ eDesc ePl = e

--interpretGetMixtures :: AppState -> Payload -> (AppState, [Effect])
interpretGetMixtures state payload = empty state

empty :: AppState -> (AppState, [Effect])
empty s = (s,[])
