module ToneMap.Core.App.Parser where

import ToneMap.Core.App.Event (Event(..))
import ToneMap.Core.App.Effect
import ToneMap.Core.App.Model
import qualified ToneMap.Core.Colours.Parser as CI
import qualified ToneMap.Core.Mixtures.Parser as MI
import qualified ToneMap.Core.Pigments.Language.Parser as PP

import ToneMap.Core.App.Effect (throwError)
import Common.Result (AppError(..))

parse :: Model -> Event -> (Model, AppEffectL ())
parse state event =
  case event of
    AEv _ -> (state, (throwError UnhandledEvent))  -- TODO - Define app event parsers
    CEv _ -> CI.parse state event
    MEv _ -> MI.parse state event
    PEv event' -> PP.parse state event'
