module Teintes.InternalDSL.App.Parser ( parseEventL ) where

import Teintes.InternalDSL.App.Event
import Teintes.InternalDSL.App.Effect
import Teintes.InternalDSL.Colours
import Teintes.InternalDSL.Mixtures
import Teintes.InternalDSL.Pigments
import Control.Monad.Free
import Control.Monad.State

parseEventL :: EventL a -> State (EffectL ()) a
parseEventL = foldFree parseEventF

parseEventF :: EventF a -> State (EffectL ()) a
parseEventF (ParseColoursStore script next) = do
  result <- parseColoursStoreL script
  return (next result)  

parseEventF (ParseMixturesStore script next) = do
  result <- parseMixturesStoreL script
  return (next result)  

parseEventF (ParsePigmentsStore script next) = do
  result <- parsePigmentsStoreL script
  return (next result)
