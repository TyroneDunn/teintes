module ToneMap.Core.Input.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( assignInput
  , startListening
  , stopListening
  , terminateApp
  , unhandledEvent )
import ToneMap.Core.Input.Language.Event
  ( InputL
  , InputF(..)
  , InputConfigurationL
  , InputConfigurationF(..)
  , InputApiL
  , InputApiF(..)
  , InputEventL
  , InputEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

append :: EffectL () -> State (Model, EffectL ()) ()
append e = do 
  (model, effects) <- get
  put (model, effects >> e)


parseInputL :: InputL a -> State (Model, EffectL ()) a
parseInputL = foldFree parseInputF

parseInputF :: InputF a -> State (Model, EffectL ()) a
parseInputF (ParseInputConfiguration script next) = do
  result <- parseInputConfigurationL script
  return (next result)

parseInputF (ParseInputApiEvent script next) = do
  result <- parseInputApiL script
  return (next result)

parseInputF (ParseInputEvent script next) = do
  result <- parseInputEventL script
  return (next result)


parseInputConfigurationL :: InputConfigurationL a -> State (Model, EffectL ()) a
parseInputConfigurationL = foldFree parseInputConfigurationF

parseInputConfigurationF :: InputConfigurationF a -> State (Model, EffectL ()) a
parseInputConfigurationF (ConfigureInput handle next) = do
  append (assignInput handle >> startListening)
  return (next ())


parseInputApiL :: InputApiL a -> State (Model, EffectL ()) a
parseInputApiL = foldFree parseInputApiF

parseInputApiF :: InputApiF a -> State (Model, EffectL ()) a
parseInputApiF (StartListeningRequest next) = do
  append startListening
  return (next ())
  
parseInputApiF (StopListeningRequest next) = do
  append stopListening
  return (next ())


parseInputEventL :: InputEventL a -> State (Model, EffectL ()) a
parseInputEventL = foldFree parseInputEventF

parseInputEventF :: InputEventF a -> State (Model, EffectL ()) a
parseInputEventF (KeyPressed c next)
  | c `elem` "qQ" = do
      append terminateApp
      return (next ())
  | otherwise     = do
      append unhandledEvent
      return (next ())
