module ToneMap.Core.Pigments.Domain.Map where

import ToneMap.Core.App.Domain
  ( ID
  , Result
  , success
  , failure
  )
import ToneMap.Core.Pigments.Domain.Pigment (Pigment)
import ToneMap.Core.Pigments.Domain.Error
  ( pigmentNotFound
  , pigmentAlreadyExists
  )
import Data.Map (Map)
import qualified Data.Map as M
  ( lookup
  , insert
  , update
  , delete
  )

type PigmentsMap = Map ID Pigment

lookupPigment :: ID -> PigmentsMap -> Result Pigment
lookupPigment pid ps =
  case M.lookup pid ps of
    Nothing -> failure (pigmentNotFound pid)
    Just p  -> success p 

insertPigment :: ID -> Pigment -> PigmentsMap -> Result PigmentsMap
insertPigment pid p ps =
  if pigmentExists pid ps
  then failure (pigmentAlreadyExists pid)
  else success (M.insert pid p ps)

updatePigment :: ID -> Pigment -> PigmentsMap -> Result PigmentsMap
updatePigment pid p' ps =
  if pigmentExists pid ps
  then success (M.update (const (Just p')) pid ps)
  else failure (pigmentNotFound pid)

deletePigment :: ID -> PigmentsMap -> Result PigmentsMap
deletePigment pid ps =
  if pigmentExists pid ps
  then success (M.delete pid ps)
  else failure (pigmentNotFound pid)

pigmentExists :: ID -> PigmentsMap -> Bool
pigmentExists pid ps =
  case M.lookup pid ps of
    Nothing -> False
    Just _  -> True
