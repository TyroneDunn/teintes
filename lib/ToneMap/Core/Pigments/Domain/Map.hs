module ToneMap.Core.Pigments.Domain.Map where

import ToneMap.Core.App.Domain.Result ( Result )
import ToneMap.Core.App.Domain.Error ( Error(..) )
import ToneMap.Core.App.Domain.ID ( ID, getID )
import ToneMap.Core.Pigments.Domain.Pigment (Pigment)
import Data.Map ( Map )
import qualified Data.Map as M
  ( lookup
  , insert
  , update
  , delete )

type PigmentsMap = Map ID Pigment

lookupPigment :: ID -> PigmentsMap -> Result Pigment
lookupPigment pid ps =
  case M.lookup pid ps of
    Nothing -> Left (ResourceNotFound ("Pigment '" ++ getID pid ++ "' not found."))
    Just p  -> Right p 

insertPigment :: ID -> Pigment -> PigmentsMap -> Result PigmentsMap
insertPigment pid p ps =
  if pigmentExists pid ps
  then Left (ResourceAlreadyExists ("Pigment '" ++ getID pid ++ "' already exists."))
  else Right (M.insert pid p ps)

updatePigment :: ID -> Pigment -> PigmentsMap -> Result PigmentsMap
updatePigment pid p' ps =
  if pigmentExists pid ps
  then Right (M.update (const (Just p')) pid ps)
  else Left (ResourceNotFound ("Pigment '" ++ getID pid ++ "' not found."))

deletePigment :: ID -> PigmentsMap -> Result PigmentsMap
deletePigment pid ps =
  if pigmentExists pid ps
  then Right (M.delete pid ps)
  else Left (ResourceNotFound ("Pigment '" ++ getID pid ++ "' not found."))

pigmentExists :: ID -> PigmentsMap -> Bool
pigmentExists pid ps =
  case M.lookup pid ps of
    Nothing -> False
    Just _  -> True
