module ToneMap.Core.App.Interpreter where

import ToneMap.Core.App.Event
import ToneMap.Core.App.Effect
import ToneMap.Core.App.Domain

data AppState = AppState

interpret :: AppState -> Event -> (AppState, [Effect])
interpret state event =
  case dDomain of
    App      -> empty state  -- TODO - Delegate interpretion to specific domain interpreters
    Colours  -> empty state 
    Mixtures -> empty state
    Pigments -> empty state
    _        -> empty state
  where
    Event eDesc ePl = event
    Description dDomain dDesc = eDesc

empty :: AppState -> (AppState, [Effect])
empty s = (s,[])
