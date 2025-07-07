module ToneMap.Core.Input.Language.Parser where

import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL(..) )
import ToneMap.Core.App.Language.Effect.Scripts ( unhandledEvent, dispatchEvent )
import ToneMap.Core.App.Language.Event ( terminateAppRequest )
import ToneMap.Core.Input.Language.Event ( InputEventL, InputEventF(..) )
import Control.Monad.Free ( Free(..) )

{- TODO
HandLe all key pressed events.
-}
parse :: Model -> EffectL () -> InputEventL () -> (Model, EffectL ())
parse model effects (Free (KeyPressed c _))
  | c `elem` "qQ" = (model, effects >> dispatchEvent terminateAppRequest)
  | otherwise     = (model, effects >> unhandledEvent)
{-  | c `elem` "dD\BS\DEL" = parse (clearInspector model) (Effect (Pure ())) next
-}

-- TODO - Define
clearInspector :: Model -> Model
clearInspector = undefined
