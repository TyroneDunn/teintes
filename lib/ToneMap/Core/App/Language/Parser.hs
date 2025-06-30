module ToneMap.Core.App.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Event ( Event(..) )
import ToneMap.Core.App.Language.Effect
import qualified ToneMap.Core.Colours.Parser as CI
import qualified ToneMap.Core.Mixtures.Parser as MI
import qualified ToneMap.Core.Pigments.Language.Parser as PP

parse :: Model -> Event -> (Model, AppEffectL ())
parse state event =
  case event of
    AEv _ -> (state, unhandledEvent)  -- TODO - Define app event parsers
    CEv _ -> CI.parse state event
    MEv _ -> MI.parse state event
    PEv event' -> PP.parse state event'
