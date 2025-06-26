module Core.Pigments.Domain.Map where

import Core.Pigments.Domain.Pigment (Pigment)
import Core.Pigments.Domain.Error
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
lookupPigment id ms =
  case M.lookup id ms of
    Nothing -> failure (pigmentNotFound id)
    Just m  -> success m 

insertPigment :: ID -> Pigment -> PigmentsMap -> Result PigmentsMap
insertPigment id m ms =
  case M.lookup id ms of
    Just _  -> failure (pigmentAlreadyExists id)
    Nothing -> success (M.insert id m ms)

updatePigment :: ID -> Pigment -> PigmentsMap -> Result PigmentsMap
updatePigment id m' ms =
  case M.lookup id ms of
    Nothing -> failure (pigmentNotFound id)
    Just m  -> success (M.update (const (Just m')) id ms)

deletePigment :: ID -> PigmentsMap -> Result PigmentsMap
deletePigment id ms =
  case M.lookup id ms of
    Nothing -> failure (pigmentNotFound id)
    Just m  -> success (M.delete id ms) 

-- maybe add pigmentExists
