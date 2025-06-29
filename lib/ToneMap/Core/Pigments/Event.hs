module ToneMap.Core.Pigments.Event where

import ToneMap.Core.Pigments.Domain (Pigment)
import Common.ID (ID)

-- TODO - Improve naming of events
--          These names reflect repository actions.
--          What is the end-users point-of-view
--        DisplayPigments? StorePigment?
data PigmentsEvent
  = GetPigmentsRequest
  | GetPigmentRequest ID
  | AddPigmentRequest ID Pigment
  deriving (Eq,Show,Read)
