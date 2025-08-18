module Teintes.Core.App.Domain.ID
  ( ID, mkID, getID, module Data.Either.Validation ) where

import Teintes.Core.App.Domain.Error ( Error(..) )
import Data.Either.Validation

newtype ID = ID String
  deriving (Ord,Eq,Show,Read)

mkID :: String -> Validation [Error] ID
mkID s = validateLength s *> Success (ID s)
  
validateLength :: String -> Validation [Error] ()
validateLength s =
  if length s >= 3
    then Success ()
    else Failure [InvalidInput ("ID '" ++ s ++ "' too short.")]
  
getID :: ID -> String
getID (ID s) = s
