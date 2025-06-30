module ToneMap.Core.App.Domain.ID
  ( ID
  , mkID
  , getID
  ) where

import ToneMap.Core.App.Domain.Result
  ( AppError(..) )
import Data.Either.Validation
  ( Validation(Success, Failure)
  , validationToEither
  )

newtype ID = ID String
  deriving (Ord,Eq)

mkID :: String -> Either [AppError] ID
mkID s = eID
  where
    vID = validateLength s *> Success (ID s)
    eID = validationToEither vID

validateLength :: String -> Validation [AppError] ()
validateLength s =
  if length s >= 4
  then Success ()
  else Failure [InvalidInput "ID too short."]
  
getID :: ID -> String
getID (ID s) = s
