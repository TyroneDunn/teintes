module ToneMap.Core.Output.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts ( assignOutput )
import ToneMap.Core.Output.Language.Event
  ( OutputL
  , OutputF(..)
  , OutputConfigurationL
  , OutputConfigurationF(..)
  , OutputApiL
  , OutputApiF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

append :: EffectL () -> State (Model, EffectL ()) ()
append e = do 
  (model, effects) <- get
  put (model, effects >> e)


parseOutputL :: OutputL a -> State (Model, EffectL ()) a
parseOutputL = foldFree parseOutputF 

parseOutputF :: OutputF a -> State (Model, EffectL ()) a
parseOutputF (ParseOutputConfiguration script next) = do
  result <- parseOutputConfigurationL script
  return (next result)

parseOutputF (ParseOutputApi script next) = do
  result <- parseOutputApiL script
  return (next result)
{-
parseOutputF (ParseOutputEvent script next) = do
  result <- parseOutputEventL script
  return (next result)
-}


parseOutputConfigurationL :: OutputConfigurationL a -> State (Model, EffectL ()) a
parseOutputConfigurationL script = foldFree parseOutputConfigurationF script

parseOutputConfigurationF :: OutputConfigurationF a -> State (Model, EffectL ()) a
parseOutputConfigurationF (ConfigureOutput handle next) = do
  append (assignOutput handle)
  return (next ())


parseOutputApiL :: OutputApiL a -> State (Model, EffectL ()) a
parseOutputApiL script = foldFree parseOutputApiF script

parseOutputApiF :: OutputApiF a -> State (Model, EffectL ()) a
parseOutputApiF (PutViewRequest _view next) = do
--  append (doSomething)
  return (next ())
