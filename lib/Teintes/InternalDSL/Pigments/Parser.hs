module Teintes.InternalDSL.Pigments.Parser where

import Teintes.InternalDSL.App.Effect
import Teintes.InternalDSL.App.Effect.Scripts
import Teintes.InternalDSL.Pigments.Event
import Control.Monad.Free
import Control.Monad.State ( State, get, put )

parsePigmentsStoreL :: PigmentsStoreL a -> State (EffectL ()) a
parsePigmentsStoreL = foldFree parsePigmentsStoreF 

parsePigmentsStoreF :: PigmentsStoreF a -> State (EffectL ()) a
parsePigmentsStoreF (ParsePigmentsStoreApi script next) = do
  result <- parsePigmentsStoreApiL script
  pure (next result)

parsePigmentsStoreApiL :: PigmentsStoreApiL a -> State (EffectL ()) a
parsePigmentsStoreApiL = foldFree parsePigmentsStoreApiF

parsePigmentsStoreApiF :: PigmentsStoreApiF a -> State (EffectL ()) a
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

append :: EffectL () -> State (EffectL ()) ()
append e = do 
  effects <- get
  put (effects >> e)
