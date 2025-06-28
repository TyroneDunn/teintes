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

import ToneMap.Core.Pigments.Domain.Pigment (Pigment(..))
import ToneMap.Core.Pigments.Domain.Store
  ( PigmentsStore(..)
  , GetPigments
  , GetPigment
  , AddPigment
  , ModifyPigment
  , RemovePigment
  , PigmentExists
  )
import ToneMap.Core.Pigments.Domain.Map
  ( PigmentsMap
  , lookupPigment
  , insertPigment
  , updatePigment
  , deletePigment
  )
import ToneMap.Core.Pigments.Domain.Error
  ( pigmentNotFound
  , pigmentAlreadyExists
  )
