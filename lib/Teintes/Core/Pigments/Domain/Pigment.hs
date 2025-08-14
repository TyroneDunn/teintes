module Teintes.Core.Pigments.Domain.Pigment where

data Pigment =
  Pigment
    { pigmentName         :: String
    , pigmentCode         :: String
    , pigmentManufacturer :: String
    , pigmentSeries       :: String
    }
  deriving (Eq, Show, Read)


{-
mkPigment :: String -> String -> String -> String -> Result Pigment
mkPigment name code man ser =

validateName :: String -> Result String
validateName name =
  if null name
  then Left (InvalidInput "Null name value.")
  else Right name
-}
