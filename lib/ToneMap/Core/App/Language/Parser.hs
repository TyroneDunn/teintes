module ToneMap.Core.App.Language.Parser ( parse ) where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Domain.Render
import ToneMap.Core.App.Language.Event
import ToneMap.Core.App.Language.Effect ( Effect(..) )
import qualified ToneMap.Core.Colours.Parser as CI
import qualified ToneMap.Core.Mixtures.Parser as MI
import qualified ToneMap.Core.Pigments.Language.Parser as PP

import Control.Monad.Free (Free(..)) -- remove

parse :: Model -> Event -> (Model, Effect ())
parse model event =
  case event of
    AEv event' -> parseAppEvent model event'   -- TODO - Define app event parsers
    CEv _      -> CI.parse model event
    MEv _      -> MI.parse model event
    PEv event' -> PP.parse model event'
--  IEv
--  OEv

{-
parse :: Event -> (Model, Effect)
parse = foldFree (parseAppEvent) script

parseAppEvent
  (parseInputEvent script next)
    - next :: (Effect -> next) or something.. it should require the prev effects
-- result: (model, (prevEffect >> someNewEffect))

I think this is doable, only way to say for sure is to get our hands dirty
-- parseX :: Model -> Effect -> Event -> (model, Effect)
-}
parseAppEvent :: Model -> AppEvent -> (Model, Effect ())
parseAppEvent model event =
  case event of
    KeyPressed k    -> parseKeyPressed model k
    RequestRender d -> renderData model d

parseKeyPressed :: Model -> Char -> (Model, Effect ())
parseKeyPressed model key
  | key `elem` "qQ"        = undefined -- quit
  | key `elem` "dD\BS\DEL" = (clearInspector model, Effect (Pure ())) -- clearView
--  | otherwise = (model, invalidInput ... )

renderData :: Model -> RenderRequestData -> (Model, Effect ())
renderData model rd =
  case rd of
    RenderPigment p      -> renderPigment model p
    RenderPigmentsMap ps -> renderPigmentsMap model ps
