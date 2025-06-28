module ToneMap.Core.Pigments.Domain.Store where

import ToneMap.Core.Pigments.Domain.Pigment (Pigment)
import ToneMap.Core.Pigments.Domain.Map (PigmentsMap)
import Common.ID (ID)
import Common.Result (Result, AppError)

data PigmentsStore =
  PigmentsStore
    { psGetPigments   :: GetPigments
    , psGetPigment    :: GetPigment
    , psAddPigment    :: AddPigment
    , psModifyPigment :: ModifyPigment
    , psRemovePigment :: RemovePigment
    , psPigmentExists :: PigmentExists
    }

type GetPigments   = IO (Result PigmentsMap)
type GetPigment    = ID -> IO (Result (ID, Pigment))
type AddPigment    = ID -> Pigment -> IO (Result ())
type ModifyPigment = ID -> Pigment -> IO (Result ())
type RemovePigment = ID -> IO (Result ())
type PigmentExists = ID -> IO (Result Bool)
