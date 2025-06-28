module ToneMap.Core.App.Effect where

import Common.Payload
import ToneMap.Core.App.Event
import ToneMap.Core.Pigments.Effect (PigmentsEffect(..))

data Effect
  = AEf AppEffect
  | PEf PigmentsEffect

data AppEffect
  = UnhandledEvent Event

unhandledEvent :: Event -> Effect
unhandledEvent = AEf . UnhandledEvent

loadPigments :: Effect
loadPigments = PEf LoadPigments
-- ...
