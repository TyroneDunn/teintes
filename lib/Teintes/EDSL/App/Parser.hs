module Teintes.EDSL.App.Parser ( parseEventL ) where

import Teintes.EDSL.App.Event
import Teintes.EDSL.App.Effect
import Teintes.EDSL.Colours
import Teintes.EDSL.Mixtures
import Teintes.EDSL.Pigments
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
