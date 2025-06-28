module ToneMap.Core.Pigments.Event where

import ToneMap.Core.Pigments.Domain (Pigment)
import Common.ID (ID)

data PigmentsEvent
  = GetPigmentsRequest
  | GetPigmentRequest ID
  | AddPigmentRequest ID Pigment
  deriving (Eq,Show,Read)
