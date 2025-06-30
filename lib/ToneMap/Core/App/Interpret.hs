module ToneMap.Core.App.Interpret where

import ToneMap.Core.App.Event (Event)
import ToneMap.Core.App.Effect (AppEffectL)
import ToneMap.Core.App.Model (Model)

type Interpret a = Model -> Event -> (Model, AppEffectL a)
