module ToneMap.Core.App.Domain.Render where

import ToneMap.Core.App.Domain.Error ( Error )
import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.Pigments.Domain ( PigmentsRenderRequestData(..) )
import ToneMap.Core.Output.Domain.View ( View )

data RenderRequestData
  = RenderError Error
  | RenderPigmentsData PigmentsRenderRequestData
  | RenderModel Model
  | RenderView View
