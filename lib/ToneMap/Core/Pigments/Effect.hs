module ToneMap.Core.Pigments.Effect where

import ToneMap.Core.Pigments.Domain (Pigment)
import Common.ID (ID)

data PigmentsEffect
  = LoadPigments
  | LoadPigment ID
  | SavePigment ID Pigment
  | EnsureNoDuplicatePigmentForAddPigment ID
  -- ...
