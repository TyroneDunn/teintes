module ToneMap.Core.App.Interpret where

import ToneMap.Core.App.Event
import ToneMap.Core.App.Effect
import ToneMap.Core.App.AppState

type Interpret = AppState -> Event -> (AppState, [Effect])
