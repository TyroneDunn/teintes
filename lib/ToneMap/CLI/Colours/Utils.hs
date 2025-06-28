module CLI.Colours.Utils where

import Core.App.Lang
import Core.Colours.Domain
import Core.Mixtures.Language.Utils (ensureMixtureExists)
import Core.Pigments.Language.Utils (ensurePigmentExists)
import CLI.App.Utils
import Common.ID (ID)
import Common.Result (AppError(InvalidInput))

putMapView :: ColoursMap -> AppM ()
putMapView = putLine . show

putColourRecordView :: (ID, Colour) -> AppM ()
putColourRecordView (id,colour) = do
  putLine ("Colour '" ++ id ++ "':")
  putLine (show colour)

queryColourDefinition :: AppM Colour
queryColourDefinition = do
  putLine "Define Colour"
  putLine "Add (1)Mixture or (2)Pigment"
  contentType <- getOption
  case contentType of
    "1" -> do
      id <- queryID
      ensureMixtureExists id
      return (Impure id)
    "2" -> do
      id <- queryID
      ensurePigmentExists id
      return (Pure id)
    _   -> throwError (InvalidInput "Invalid selection.") 

