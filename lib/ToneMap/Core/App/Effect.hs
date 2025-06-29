module ToneMap.Core.App.Effect where

import ToneMap.Core.App.Event
import ToneMap.Core.Pigments.Effect (PigmentsEffect(..))
import Common.ID (ID)

data Effect
  = AEf AppEffect
  | PEf PigmentsEffect

data AppEffect
  = UnhandledEvent Event

unhandledEvent :: Event -> Effect
unhandledEvent = AEf . UnhandledEvent

loadPigments :: Effect
loadPigments = PEf LoadPigments

loadPigment :: ID -> Effect
loadPigment = PEf . LoadPigment
-- ...
