module ToneMap.Core.Colours.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.Colours.Language.Event
  ( ColoursStoreDeclarationL
  , ColoursStoreDeclarationF(..)
  , ColoursStoreApiL
  , ColoursStoreApiF(..)
  , ColoursStoreEventL
  , ColoursStoreEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State )

parseColoursStoreDeclarationL :: ColoursStoreDeclarationL a -> State (Model, EffectL ()) a
parseColoursStoreDeclarationL = foldFree parseColoursStoreDeclarationF

parseColoursStoreDeclarationF :: ColoursStoreDeclarationF a -> State (Model, EffectL ()) a 
parseColoursStoreDeclarationF (DeclareStore _schema next) = do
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
