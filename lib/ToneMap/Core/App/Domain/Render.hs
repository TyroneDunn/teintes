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

--clearInspector :: Model -> Model
--clearInspector = undefined

pageInspector :: Model -> Model
pageInspector = undefined

renderPigment model p =
  let r = formatPigment p
      model' = updateInspectorModel r model
  in  (model', nothing)

renderPigmentsMap model p = undefined

updateInspectorModel :: Text -> Model -> Model
updateInspectorModel = undefined





-- TODO - define empty script definition
nothing = undefined


-- TODO - move format functions to appropriate module
formatPigment p = undefined
formatPigmentsMap ps = undefined
