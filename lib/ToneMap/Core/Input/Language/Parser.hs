module ToneMap.Core.Input.Language.Parser where

import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL(..) )
import ToneMap.Core.App.Language.Effect.Scripts
  ( assignInput
  , dispatchEvent
  , startListening
  , stopListening
  , unhandledEvent
  )
import ToneMap.Core.App.Language.Event
  ( requestTerminateApp )
import ToneMap.Core.Input.Language.Event
  ( InputDeclarationF(..)
  , InputDeclarationL
  , InputApiF(..)
  , InputApiL
  , InputEventF(..)
  , InputEventL
  )
import Control.Monad.Free ( Free(..), foldFree )
import Control.Monad.State ( State(..), modify, get, put )

parseInputDeclarationL :: InputDeclarationL a -> State (Model, EffectL ()) a
parseInputDeclarationL = foldFree parseInputDeclarationF

parseInputDeclarationF :: InputDeclarationF a -> State (Model, EffectL ()) a
parseInputDeclarationF (DeclareInput handle next) = do
  (model, effects) <- get
  put (model, effects >> assignInput handle)
  return (next ())


parseInputApiL :: InputApiL a -> State (Model, EffectL ()) a
parseInputApiL = foldFree parseInputApiF

parseInputApiF :: InputApiF a -> State (Model, EffectL ()) a
parseInputApiF (StartListeningRequest next) = do
  (model, effects) <- get
  put (model, effects >> startListening)
  return (next ())
  
parseInputApiF (StopListeningRequest next) = do
  (model, effects) <- get
  put (model, effects >> stopListening)
  return (next ())


parseInputEventL :: InputEventL a -> State (Model, EffectL ()) a
parseInputEventL = foldFree parseInputEventF

parseInputEventF :: InputEventF a -> State (Model, EffectL ()) a
parseInputEventF (KeyPressed c next)
  | c `elem` "qQ" = do
      (model, effects) <- get
      put (model, effects >> dispatchEvent requestTerminateApp)
      return (next ())
  | otherwise     = do
      (model, effects) <- get
      put (model, effects >> unhandledEvent)
      return (next ())
      --  | c `elem` "dD\BS\DEL" = parse (clearInspector model) (Effect (Pure ())) next
