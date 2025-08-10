module ToneMap.Core.Colours.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.Colours.Language.Event
  ( ColoursStoreL
  , ColoursStoreF(..)
  , ColoursStoreConfigurationL
  , ColoursStoreConfigurationF(..)
  , ColoursStoreApiL
  , ColoursStoreApiF(..)
  , ColoursStoreEventL
  , ColoursStoreEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State )

-- TODO - Complete Implementation


parseColoursStoreL :: ColoursStoreL a -> State (Model, EffectL ()) a
parseColoursStoreL = foldFree parseColoursStoreF 

parseColoursStoreF :: ColoursStoreF a -> State (Model, EffectL ()) a
parseColoursStoreF (ParseColoursStoreConfiguration script next) = do
  result <- parseColoursStoreConfigurationL script
  return (next result)

parseColoursStoreF (ParseColoursStoreApi script next) = do
  result <- parseColoursStoreApiL script
  return (next result)

parseColoursStoreF (ParseColoursStoreEvent script next) = do
  result <- parseColoursStoreEventL script
  return (next result)


parseColoursStoreConfigurationL :: ColoursStoreConfigurationL a -> State (Model, EffectL ()) a
parseColoursStoreConfigurationL = foldFree parseColoursStoreConfigurationF

parseColoursStoreConfigurationF :: ColoursStoreConfigurationF a -> State (Model, EffectL ()) a 
parseColoursStoreConfigurationF (ConfigStore _schema next) = do
  return (next ())


parseColoursStoreApiL :: ColoursStoreApiL a -> State (Model, EffectL ()) a
parseColoursStoreApiL = foldFree parseColoursStoreApiF

parseColoursStoreApiF :: ColoursStoreApiF a -> State (Model, EffectL ()) a
parseColoursStoreApiF (LoadColoursRequest next) = do
  return (next ())

parseColoursStoreApiF (LoadColourRequest _cid next) = do
  return (next ())

parseColoursStoreApiF (StoreColourRequest _cid _c next) = do
  return (next ())


parseColoursStoreEventL :: ColoursStoreEventL a -> State (Model, EffectL ()) a
parseColoursStoreEventL = foldFree parseColoursStoreEventF

parseColoursStoreEventF :: ColoursStoreEventF a -> State (Model, EffectL ()) a
parseColoursStoreEventF (ColoursLoaded _cs next) = do
  return (next ())

parseColoursStoreEventF (LoadColoursFailed _err next) = do
  return (next ())

parseColoursStoreEventF (ColourLoaded _cid _c next) = do
  return (next ())

parseColoursStoreEventF (LoadColourFailed _cid _err next) = do
  return (next ())

parseColoursStoreEventF (ColourStored _cid _c next) = do
  return (next ())

parseColoursStoreEventF (StoreColourFailed _cid _c _err next) = do
  return (next ())
