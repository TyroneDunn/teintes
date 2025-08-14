module Teintes.Core.Pigments.Language.Parser where

import Teintes.Core.App.Domain ( Model )
import Teintes.Core.App.Language.Effect ( EffectL )
import Teintes.Core.App.Language.Effect.Scripts
import Teintes.Core.Pigments.Language.Event
  ( PigmentsStoreL
  , PigmentsStoreF(..)
  , PigmentsStoreConfigurationL
  , PigmentsStoreConfigurationF(..)
  , PigmentsStoreApiL
  , PigmentsStoreApiF(..)
  , PigmentsStoreEventL
  , PigmentsStoreEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

append :: EffectL () -> State (Model, EffectL ()) ()
append e = do 
  (model, effects) <- get
  put (model, effects >> e)


parsePigmentsStoreL :: PigmentsStoreL a -> State (Model, EffectL ()) a
parsePigmentsStoreL = foldFree parsePigmentsStoreF 

parsePigmentsStoreF :: PigmentsStoreF a -> State (Model, EffectL ()) a
parsePigmentsStoreF (ParsePigmentsStoreConfiguration script next) = do
  result <- parsePigmentsStoreConfigurationL script
  pure (next result)

parsePigmentsStoreF (ParsePigmentsStoreApi script next) = do
  result <- parsePigmentsStoreApiL script
  pure (next result)

parsePigmentsStoreF (ParsePigmentsStoreEvent script next) = do
  result <- parsePigmentsStoreEventL script
  pure (next result)


parsePigmentsStoreConfigurationL :: PigmentsStoreConfigurationL a -> State (Model, EffectL ()) a
parsePigmentsStoreConfigurationL = foldFree parsePigmentsStoreConfigurationF

parsePigmentsStoreConfigurationF :: PigmentsStoreConfigurationF a -> State (Model, EffectL ()) a
parsePigmentsStoreConfigurationF (ConfigStore schema next) = do
  append (initPigmentsStore schema)
  pure (next ())


parsePigmentsStoreApiL :: PigmentsStoreApiL a -> State (Model, EffectL ()) a
parsePigmentsStoreApiL = foldFree parsePigmentsStoreApiF

parsePigmentsStoreApiF :: PigmentsStoreApiF a -> State (Model, EffectL ()) a
parsePigmentsStoreApiF (ShowPigmentRequest pid next) = do
  append (showPigmentWorkflow pid)
  pure (next ())

parsePigmentsStoreApiF (ShowPigmentsRequest next) = do
  append showPigmentsWorkflow
  pure (next ())

parsePigmentsStoreApiF (StorePigmentRequest pid pigment next) = do
  append (addPigmentWorkflow pid pigment)
  pure (next ())

parsePigmentsStoreApiF (RemovePigmentRequest pid next) = do
  append (removePigmentWorkflow pid)
  pure (next ())

parsePigmentsStoreApiF (ModifyPigmentRequest pid pigment next) = do
  append (modifyPigmentWorkflow pid pigment)
  pure (next ())


-- TODO - Define PigmentsStoreEventL parsers
parsePigmentsStoreEventL :: PigmentsStoreEventL a -> State (Model, EffectL ()) a
parsePigmentsStoreEventL = foldFree parsePigmentsStoreEventF

parsePigmentsStoreEventF :: PigmentsStoreEventF a -> State (Model, EffectL ()) a
parsePigmentsStoreEventF (PigmentLoaded _pid _pigment next) = do
  pure (next ())

parsePigmentsStoreEventF (LoadPigmentFailure _pid _err next) = do
  pure (next ())

parsePigmentsStoreEventF (PigmentsLoaded _pigments next) = do
  pure (next ())

parsePigmentsStoreEventF (LoadPigmentsFailure _err next) = do
  pure (next ())

parsePigmentsStoreEventF (PigmentStored _pid _pigment next) = do
  pure (next ())

parsePigmentsStoreEventF (StorePigmentFailure _pid _pigment _error next) = do
  pure (next ())
