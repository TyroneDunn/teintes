module ToneMap.Core.Pigments.Domain.Map where

import ToneMap.Core.Pigments.Domain.Pigment (Pigment)
import ToneMap.Core.Pigments.Domain.Error
  ( pigmentNotFound
  , pigmentAlreadyExists
  )
import Common.ID (ID)
import Common.Result (Result, success, failure)
import qualified Data.Map as M
  ( Map
  , lookup
  , insert
  , update
  , delete
  )

type PigmentsMap = M.Map ID Pigment

lookupPigment :: ID -> PigmentsMap -> Result Pigment
lookupPigment pid ps =
  case M.lookup pid ps of
    Nothing -> failure (pigmentNotFound pid)
    Just p  -> success p 

insertPigment :: ID -> Pigment -> PigmentsMap -> Result PigmentsMap
insertPigment pid p ps =
  case M.lookup pid ps of
    Just _  -> failure (pigmentAlreadyExists pid)
    Nothing -> success (M.insert pid p ps)

updatePigment :: ID -> Pigment -> PigmentsMap -> Result PigmentsMap
updatePigment pid p' ps =
  case M.lookup pid ps of
    Nothing -> failure (pigmentNotFound pid)
    Just _  -> success (M.update (const (Just p')) pid ps)

deletePigment :: ID -> PigmentsMap -> Result PigmentsMap
deletePigment pid ps =
  case M.lookup pid ps of
    Nothing -> failure (pigmentNotFound pid)
    Just _  -> success (M.delete pid ps) 
