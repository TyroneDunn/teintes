module ToneMap.Core.App.Interpret where

import ToneMap.Core.App.Event (Event)
import ToneMap.Core.App.Effect (Effect)
import ToneMap.Core.App.Model (Model)

type Interpret = Model -> Event -> (Model, [Effect])
