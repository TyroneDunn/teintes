{-# LANGUAGE GADTs #-}
module ToneMap.Core.Pigments.Language.Effect where

import ToneMap.Core.App.Domain
  ( ID
  , Result
  )
import ToneMap.Core.Pigments.Domain
  ( Pigment
  , PigmentsMap
  )

-- TODO - Rename to PigmentStoreControl 
data PigmentsStoreEffect a where
  LoadPigments
    :: PigmentsStoreEffect (Result PigmentsMap)
    
  LoadPigment
    :: ID
    -> PigmentsStoreEffect (Result Pigment)
    
  SavePigment
    :: ID
    -> Pigment
    -> PigmentsStoreEffect (Result ())
  
  CheckPigmentExists
    :: ID
    -> PigmentsStoreEffect (Result Bool)
  -- ...

loadPigments
  :: PigmentsStoreEffect (Result PigmentsMap)
loadPigments = LoadPigments

loadPigment
  :: ID
  -> PigmentsStoreEffect (Result Pigment)
loadPigment = LoadPigment

savePigment
  :: ID
  -> Pigment
  -> PigmentsStoreEffect (Result ())
savePigment = SavePigment

checkPigmentExists
  :: ID
  -> PigmentsStoreEffect (Result Bool)
checkPigmentExists = CheckPigmentExists
