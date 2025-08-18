module Teintes.Core.App.Language.Parser ( parseEventL ) where

import Teintes.Core.App.Language.Event
import Teintes.Core.App.Language.Effect
import Teintes.Core.Colours.Language
import Teintes.Core.Mixtures.Language
import Teintes.Core.Pigments.Language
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
