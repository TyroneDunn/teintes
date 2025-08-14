module Teintes.Core.App.Domain.Render where

import Teintes.Core.App.Domain.Error ( Error )
import Teintes.Core.Pigments.Domain ( PigmentsRenderRequestData(..) )

data RenderRequestData
  = RenderError Error
  | RenderPigmentsData PigmentsRenderRequestData
