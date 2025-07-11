module ToneMap.Core.App.Domain.Render where

import ToneMap.Core.App.Domain.Error ( Error )
import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.Pigments.Domain ( PigmentsRenderRequestData(..) )

data RenderRequestData
  = RenderError Error
  | RenderPigmentsData PigmentsRenderRequestData
  | RenderModel (Maybe Model) Model
