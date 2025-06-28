module ToneMap.Core.App.Event where

import ToneMap.Core.Colours.Event (ColoursEvent(..))
import ToneMap.Core.Mixtures.Event (MixturesEvent(..))
import ToneMap.Core.Pigments.Event (PigmentsEvent(..))

data Event
  = PEv PigmentsEvent
  | MEv MixturesEvent
  | CEv ColoursEvent
  deriving (Show,Read)


-- sample data
e1 :: Event
e1 = PEv (GetPigmentRequest "asdf")
-- TODO - remove sample data
