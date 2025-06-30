module ToneMap.Core.App.Language.Event where

import ToneMap.Core.Colours.Event (ColoursEvent(..))
import ToneMap.Core.Mixtures.Event (MixturesEvent(..))
import ToneMap.Core.Pigments.Language.Event (PigmentsEvent(..))

data Event
  = AEv AppEvent
  | PEv PigmentsEvent
  | MEv MixturesEvent
  | CEv ColoursEvent

data AppEvent = AppEvent
  deriving (Show,Read)
