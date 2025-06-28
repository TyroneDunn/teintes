module ToneMap.Core.App.Interpreter where

import ToneMap.Core.App.AppState
import ToneMap.Core.App.Event
import ToneMap.Core.App.Effect
import ToneMap.Core.App.Domain
import ToneMap.Core.App.Interpret
import ToneMap.Core.App.Effects.UnhandledEvent
import qualified ToneMap.Core.Colours.Interpreter as CI
import qualified ToneMap.Core.Mixtures.Interpreter as MI
import qualified ToneMap.Core.Pigments.Interpreter as PI

interpret :: Interpret
interpret state event =
  case domain of
    App      -> empty state  -- TODO - Define app event interpreters
    Colours  -> CI.interpret state event
    Mixtures -> MI.interpret state event
    Pigments -> PI.interpret state event
  where
    Event domain _ _ = event

empty :: AppState -> (AppState, [Effect])
empty s = (s,[])
