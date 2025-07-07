module ToneMap.Core.Input.Language.Parser where

import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL(..) )
import ToneMap.Core.App.Language.Effect.Scripts ( unhandledEvent, dispatchEvent )
import ToneMap.Core.App.Language.Event ( terminateAppRequest )
import ToneMap.Core.Input.Language.Event
  ( InputDeclarationL, InputApiL, InputEventL, InputEventF(..) )
import Control.Monad.Free ( Free(..) )

parseInputDeclaration :: Model -> EffectL () -> InputDeclarationL () -> (Model, EffectL ())
parseInputDeclaration = undefined

parseInputApi :: Model -> EffectL () -> InputApiL () -> (Model, EffectL ())
parseInputApi = undefined

{- TODO
HandLe all key pressed events.
-}
parseInputEvent :: Model -> EffectL () -> InputEventL () -> (Model, EffectL ())
parseInputEvent model effects (Free (KeyPressed c _))
  | c `elem` "qQ" = (model, effects >> dispatchEvent terminateAppRequest)
  | otherwise     = (model, effects >> unhandledEvent)
{-  | c `elem` "dD\BS\DEL" = parse (clearInspector model) (Effect (Pure ())) next
-}

-- TODO - Define
clearInspector :: Model -> Model
clearInspector = undefined
