module ToneMap.Core.Pigments.Domain
  ( Pigment(..)
  , PigmentsStore(..)
  , GetPigments
  , GetPigment
  , AddPigment
  , ModifyPigment
  , RemovePigment
  , PigmentExists
  , PigmentsMap
  , lookupPigment
  , insertPigment
  , updatePigment
  , deletePigment
  , pigmentNotFound
  , pigmentAlreadyExists
  ) where

import Core.Pigments.Domain.Pigment (Pigment(..))
import Core.Pigments.Domain.Store
  ( PigmentsStore(..)
  , GetPigments
  , GetPigment
  , AddPigment
  , ModifyPigment
  , RemovePigment
  , PigmentExists
  )
import Core.Pigments.Domain.Map
  ( PigmentsMap
  , lookupPigment
  , insertPigment
  , updatePigment
  , deletePigment
  )
import Core.Pigments.Domain.Error
  ( pigmentNotFound
  , pigmentAlreadyExists
  )
