module ToneMap.Core.App.Interpreter where

import ToneMap.Core.App.Event
import ToneMap.Core.App.Effect

type AppState = undefined

interpret :: AppState -> Event -> (AppState, [Effect])
interpret state event = undefined
