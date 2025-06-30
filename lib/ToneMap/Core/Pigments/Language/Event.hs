module ToneMap.Core.Pigments.Language.Event where

import ToneMap.Core.App.Domain ( ID )
import ToneMap.Core.Pigments.Domain ( Pigment )

-- TODO - Improve naming of events
--          These names reflect repository actions.
--          What is the end-users point-of-view
--        DisplayPigments? StorePigment?
data PigmentsEvent
  = GetPigmentsRequest
  | GetPigmentRequest ID
  | AddPigmentRequest ID Pigment
  | PigmentAdded ID Pigment
  | AddPigmentFaiure ID Pigment Error
  deriving (Eq)

type Error = String
