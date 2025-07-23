module ToneMap.Core.Mixtures.Language.Parser where

import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.Mixtures.Language.Event
  ( MixturesStoreL
  , MixturesStoreF(..)
  , MixturesStoreConfigurationL
  , MixturesStoreConfigurationF(..)
  , MixturesStoreApiL
  , MixturesStoreApiF(..)
  , MixturesStoreEventL
  , MixturesStoreEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State )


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
parseMixturesStoreApiF (LoadMixturesRequest next) = do
  return (next ())
  
parseMixturesStoreApiF (LoadMixtureRequest _mid next) = do
  return (next ())
  
parseMixturesStoreApiF (StoreMixtureRequest _mid _mixture next) = do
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
