module ToneMap.Core.App.Interpret where

import ToneMap.Core.App.Event (Event)
import ToneMap.Core.App.Effect (Effect)
import ToneMap.Core.App.AppState (AppState)

type Interpret = AppState -> Event -> (AppState, [Effect])
