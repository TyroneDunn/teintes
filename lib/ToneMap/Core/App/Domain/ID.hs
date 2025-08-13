module ToneMap.Core.App.Domain.ID
  ( ID, mkID, mkID', getID ) where

import ToneMap.Core.App.Domain.Error ( Error(..) )
import Data.Either.Validation
  ( Validation(..)
  , validationToEither )

newtype ID = ID String
  deriving (Ord,Eq,Show,Read)

mkID :: String -> Either [Error] ID
mkID s = eID
  where
    vID = validateLength s *> Success (ID s)
    eID = validationToEither vID

mkID' :: String -> Validation [Error] ID
mkID' s = validateLength s *> Success (ID s)
  
validateLength :: String -> Validation [Error] ()
validateLength s =
  if length s >= 3
    then Success ()
    else Failure [InvalidInput ("ID '" ++ s ++ "' too short.")]
  
getID :: ID -> String
getID (ID s) = s
