module ToneMap.Core.Input.Language.Parser where

import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.App.Language.Effect ( Effect(..), unhandledEvent )
import ToneMap.Core.Input.Language.Event ( InputEventL, InputEventF(..) )
import Control.Monad.Free ( Free(..) )


{- TODO
HandLe key pressed events.
  * Map key presses to app request events.
-}
parseInputEvent :: Model -> Effect () -> InputEventL () -> (Model, Effect ())
parseInputEvent model prev (Free (KeyPressed c _))
  = undefined
{-
  | c `elem` "qQ"        = undefined -- add quit event
  | c `elem` "dD\BS\DEL" = parse (clearInspector model) (Effect (Pure ())) next
  | otherwise = parse model (prev >> unhandledEvent) next 
-}

-- TODO - Define
clearInspector :: Model -> Model
clearInspector = undefined
