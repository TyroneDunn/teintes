module ToneMap.Core.Pigments.Domain.Map where

import ToneMap.Core.App.Domain.ID ( ID, getID )
import ToneMap.Core.Pigments.Domain.Pigment (Pigment)
import ToneMap.Core.Pigments.Domain.Error
  ( PigmentsError
  , pigmentNotFound
  , pigmentAlreadyExists )
import Data.Map ( Map )
import qualified Data.Map as M
  ( lookup
  , insert
  , update
  , delete )

type PigmentsMap = Map ID Pigment

lookupPigment :: ID -> PigmentsMap -> Either PigmentsError Pigment
lookupPigment pid ps =
  case M.lookup pid ps of
    Nothing -> Left (pigmentNotFound ("Pigment '" ++ getID pid ++ "' not found."))
    Just p  -> Right p 

insertPigment :: ID -> Pigment -> PigmentsMap -> Either PigmentsError PigmentsMap
insertPigment pid p ps =
  if pigmentExists pid ps
  then Left (pigmentAlreadyExists ("Pigment '" ++ getID pid ++ "' already exists."))
  else Right (M.insert pid p ps)

updatePigment :: ID -> Pigment -> PigmentsMap -> Either PigmentsError PigmentsMap
updatePigment pid p' ps =
  if pigmentExists pid ps
  then Right (M.update (const (Just p')) pid ps)
  else Left (pigmentNotFound ("Pigment '" ++ getID pid ++ "' not found."))

deletePigment :: ID -> PigmentsMap -> Either PigmentsError PigmentsMap
deletePigment pid ps =
  if pigmentExists pid ps
  then Right (M.delete pid ps)
  else Left (pigmentNotFound ("Pigment '" ++ getID pid ++ "' not found."))

pigmentExists :: ID -> PigmentsMap -> Bool
pigmentExists pid ps =
  case M.lookup pid ps of
    Nothing -> False
    Just _  -> True
