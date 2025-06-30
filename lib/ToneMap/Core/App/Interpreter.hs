module ToneMap.Core.App.Interpreter where

import ToneMap.Core.App.Event (Event(..))
import ToneMap.Core.App.Effect
import ToneMap.Core.App.Model
import qualified ToneMap.Core.Colours.Interpreter as CI
import qualified ToneMap.Core.Mixtures.Interpreter as MI
import qualified ToneMap.Core.Pigments.Language.Parser as PP

import ToneMap.Core.App.Effect (throwError)
import Common.Result (AppError(..))

interpret :: Model -> Event -> (Model, AppEffectL ())
interpret state event =
  case event of
    AEv _ -> (state, (throwError UnhandledEvent))  -- TODO - Define app event interpreters
    CEv _ -> CI.interpret state event
    MEv _ -> MI.interpret state event
    PEv event' -> PP.parse state event'
