module ToneMap.Core.Pigments.Domain.Render where

import ToneMap.Core.Pigments.Domain.Pigment ( Pigment )
import ToneMap.Core.Pigments.Domain.Map ( PigmentsMap )

data PigmentsRenderRequestData
  = RequestPigmentRender Pigment
  | RequestPigmentsRender PigmentsMap
