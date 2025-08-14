module Teintes.Core.Pigments.Domain.Render where

import Teintes.Core.Pigments.Domain.Pigment ( Pigment )
import Teintes.Core.Pigments.Domain.Map ( PigmentsMap )

data PigmentsRenderRequestData
  = RequestPigmentRender Pigment
  | RequestPigmentsRender PigmentsMap
