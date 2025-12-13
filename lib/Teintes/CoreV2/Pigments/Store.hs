module Teintes.Core.Pigments.Store where

import Teintes.Core.App.ID ( ID )
import Teintes.Core.App.Result ( Result )
import Teintes.Core.Pigments.Pigment ( Pigment )
import Teintes.Core.Pigments.Map ( PigmentsMap )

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
