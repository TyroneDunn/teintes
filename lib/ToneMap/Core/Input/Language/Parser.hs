module ToneMap.Core.Input.Language.Parser where

import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL(..) )
import ToneMap.Core.App.Language.Effect.Scripts
  ( assignInput
  , empty
  , dispatchEvent
  , startListening
  , stopListening
  , unhandledEvent
  )
import ToneMap.Core.App.Language.Event ( terminateAppRequest, EventF(..) )
import ToneMap.Core.Input.Language.Event
  ( InputDeclarationF(..)
  , InputDeclarationL
  , InputApiF(..)
  , InputApiL
  , InputEventF(..)
  , InputEventL
  )
import Control.Monad.Free ( Free(..) )

parseInputDeclaration :: Model -> EffectL a -> InputDeclarationL () -> (Model, EffectL ())
parseInputDeclaration model effects (Free (DeclareInput handle _)) =
  (model, effects >> assignInput handle)


parseInputApi :: Model -> EffectL a -> InputApiL () -> (Model, EffectL ())
parseInputApi model effects (Free (StartListeningRequest _)) =
  (model, effects >> startListening >> empty)

parseInputApi model effects (Free (StopListeningRequest _)) =
  (model, effects >> stopListening >> empty)


-- TODO - HandLe all key pressed events
parseInputEvent :: Model -> EffectL a -> InputEventL () -> (Model, EffectL ())
parseInputEvent model effects (Free (KeyPressed c _))
  | c `elem` "qQ" = (model, effects >> dispatchEvent terminateAppRequest)
  | otherwise     = (model, effects >> unhandledEvent)
--  | c `elem` "dD\BS\DEL" = parse (clearInspector model) (Effect (Pure ())) next
