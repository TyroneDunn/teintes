module Teintes.CoreV2.Pure where

data PureTone =
  PureTone { pureToneName         :: String
           , pureToneCode         :: String
           , pureToneManufacturer :: String
           , pureToneSeries       :: String
           }
  deriving (Eq, Show, Read)


{-
mkPureTone :: String -> String -> String -> String -> Result PureTone
mkPureTone name code man ser =

validateName :: String -> Result String
validateName name =
  if null name
  then Left (InvalidInput "Null name value.")
  else Right name
-}
