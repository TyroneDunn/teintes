module Teintes.Core.Mixtures.Language.Parser where

import Teintes.Core.App.Language.Effect
import Teintes.Core.App.Language.Effect.Scripts
import Teintes.Core.Mixtures.Language.Event
import Control.Monad.Free
import Control.Monad.State ( State, get, put )

parseMixturesStoreL :: MixturesStoreL a -> State (EffectL ()) a
parseMixturesStoreL = foldFree parseMixturesStoreF 

parseMixturesStoreF :: MixturesStoreF a -> State (EffectL ()) a
parseMixturesStoreF (ParseMixturesStoreApi script next) = do
  result <- parseMixturesStoreApiL script
  return (next result)


parseMixturesStoreApiL :: MixturesStoreApiL a -> State (EffectL ()) a
parseMixturesStoreApiL = foldFree parseMixturesStoreApiF

parseMixturesStoreApiF :: MixturesStoreApiF a -> State (EffectL ()) a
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


append :: EffectL () -> State (EffectL ()) ()
append e = do 
  effects <- get
  put (effects >> e)
