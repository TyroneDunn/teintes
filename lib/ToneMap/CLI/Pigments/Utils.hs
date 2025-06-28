module CLI.Pigments.Utils where

import CLI.App.Utils
import Core.App.Lang (AppM)
import Core.Pigments.Domain (Pigment(..))

-- TODO : impl null input error handling
queryPigmentDefinition :: AppM Pigment
queryPigmentDefinition = do
  putString "Name: "
  name <- getString
  putString "Code: "
  code <- getString
  putString "Manufacturer: "
  man <- getString
  putString "Series: "
  series <- getString
  return (Pigment name code man series)
