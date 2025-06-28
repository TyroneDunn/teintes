module ToneMap.Core.App.Interpreter where

import ToneMap.Core.App.AppState
import ToneMap.Core.App.Event
import ToneMap.Core.App.Effect
import ToneMap.Core.App.Domain
import ToneMap.Core.App.Interpret
import ToneMap.Core.App.Effects.UnhandledEvent
import qualified ToneMap.Core.Pigments.Interpreter as P

interpret :: Interpret
interpret state event =
  case domain of
    App      -> empty state  -- TODO - Delegate interpretion to specific domain interpreters
    Colours  -> empty state 
    Mixtures -> empty state
    Pigments -> P.interpret state event
  where
    Event domain _ _ = event

empty :: AppState -> (AppState, [Effect])
empty s = (s,[])
