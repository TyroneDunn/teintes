module Teintes.Core.Pigments.Domain.Store where

import Teintes.Core.App.Domain.ID ( ID )
import Teintes.Core.App.Domain.Result ( Result )
import Teintes.Core.Pigments.Domain.Pigment ( Pigment )
import Teintes.Core.Pigments.Domain.Map ( PigmentsMap )

data PigmentsStore =
  PigmentsStore { psGetPigments   :: GetPigments
                , psGetPigment    :: GetPigment
                , psAddPigment    :: AddPigment
                , psModifyPigment :: ModifyPigment
                , psRemovePigment :: RemovePigment
                , psPigmentExists :: PigmentExists }

type GetPigments   = IO (Result PigmentsMap)
type GetPigment    = ID -> IO (Result (ID, Pigment))
type AddPigment    = ID -> Pigment -> IO (Result ())
type ModifyPigment = ID -> Pigment -> IO (Result ())
type RemovePigment = ID -> IO (Result ())
type PigmentExists = ID -> IO (Result Bool)
