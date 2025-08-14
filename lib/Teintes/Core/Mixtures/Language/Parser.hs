module Teintes.Core.Mixtures.Language.Parser where

import Teintes.Core.App.Domain.Model ( Model )
import Teintes.Core.App.Language.Effect ( EffectL )
import Teintes.Core.App.Language.Effect.Scripts
import Teintes.Core.Mixtures.Language.Event
  ( MixturesStoreL
  , MixturesStoreF(..)
  , MixturesStoreConfigurationL
  , MixturesStoreConfigurationF(..)
  , MixturesStoreApiL
  , MixturesStoreApiF(..)
  , MixturesStoreEventL
  , MixturesStoreEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )


parseMixturesStoreL :: MixturesStoreL a -> State (Model, EffectL ()) a
parseMixturesStoreL = foldFree parseMixturesStoreF 

parseMixturesStoreF :: MixturesStoreF a -> State (Model, EffectL ()) a
parseMixturesStoreF (ParseMixturesStoreConfiguration script next) = do
  result <- parseMixturesStoreConfigurationL script
  return (next result)

parseMixturesStoreF (ParseMixturesStoreApi script next) = do
  result <- parseMixturesStoreApiL script
  return (next result)

parseMixturesStoreF (ParseMixturesStoreEvent script next) = do
  result <- parseMixturesStoreEventL script
  return (next result)


parseMixturesStoreConfigurationL :: MixturesStoreConfigurationL a -> State (Model, EffectL ()) a
parseMixturesStoreConfigurationL = foldFree parseMixturesStoreConfigurationF

parseMixturesStoreConfigurationF :: MixturesStoreConfigurationF a -> State (Model, EffectL ()) a
parseMixturesStoreConfigurationF (ConfigStore _schema next) = do
  return (next ())


parseMixturesStoreApiL :: MixturesStoreApiL a -> State (Model, EffectL ()) a
parseMixturesStoreApiL = foldFree parseMixturesStoreApiF

parseMixturesStoreApiF :: MixturesStoreApiF a -> State (Model, EffectL ()) a
parseMixturesStoreApiF (ShowMixturesRequest next) = do
  append showMixturesWorkflow
  return (next ())
  
parseMixturesStoreApiF (ShowMixtureRequest mid next) = do
  append (showMixtureWorkflow mid)
  return (next ())
  
parseMixturesStoreApiF (StoreMixtureRequest mid mixture next) = do
  append (addMixtureWorkflow mid mixture)
  return (next ())
  
parseMixturesStoreApiF (RemoveMixtureRequest mid next) = do
  append (removeMixtureWorkflow mid)
  return (next ())

parseMixturesStoreApiF (AppendMixtureUnitRequest mid mu next) = do
  append (appendMixtureUnitWorkflow mid mu)
  return (next ())


parseMixturesStoreEventL :: MixturesStoreEventL a -> State (Model, EffectL ()) a
parseMixturesStoreEventL = foldFree parseMixturesStoreEventF

parseMixturesStoreEventF :: MixturesStoreEventF a -> State (Model, EffectL ()) a
parseMixturesStoreEventF (MixturesLoaded _ms next) = do
  return (next ())

parseMixturesStoreEventF (LoadMixturesFailure _err next) = do
  return (next ())

parseMixturesStoreEventF (MixtureLoaded _mid _mixture next) = do
  return (next ())

parseMixturesStoreEventF (LoadMixtureFailure _mid _err next) = do
  return (next ())

parseMixturesStoreEventF (MixtureStored _mid _mixture next) = do
  return (next ())

parseMixturesStoreEventF (StoreMixtureFailure _mid _mixture _err next) = do
  return (next ())


append :: EffectL () -> State (Model, EffectL ()) ()
append e = do 
  (model, effects) <- get
  put (model, effects >> e)
