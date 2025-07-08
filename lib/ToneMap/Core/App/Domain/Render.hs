module ToneMap.Core.App.Domain.Render where

import ToneMap.Core.App.Domain ( Error, Model )
import ToneMap.Core.Pigments.Domain 
import Data.Text ( Text )

data RenderRequestData
  = RenderError Error
  | RenderPigment Pigment
  | RenderPigments PigmentsMap
  | RenderModel (Maybe Model) Model
-- | ...
