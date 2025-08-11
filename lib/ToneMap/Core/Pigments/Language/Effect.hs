module ToneMap.Core.Pigments.Language.Effect where

import ToneMap.Core.App.Domain ( ID, Result, StoreSchema )
import ToneMap.Core.Pigments.Domain ( Pigment, PigmentsMap )
import Control.Monad.Free ( Free(..) )

data PigmentsStoreInitialisationF next
  = InitialisePigmentsStore StoreSchema (() -> next)

instance Functor PigmentsStoreInitialisationF where
  fmap g (InitialisePigmentsStore schema next)
    = InitialisePigmentsStore schema (g . next) 

type PigmentsStoreInitialisationL = Free PigmentsStoreInitialisationF

initPigmentsStore :: StoreSchema -> PigmentsStoreInitialisationL ()
initPigmentsStore schema = Free (InitialisePigmentsStore schema Pure)


data PigmentsStoreControlF next
  = LoadPigments (Result PigmentsMap -> next)
  | LoadPigment ID (Result Pigment -> next)
  | StorePigment ID Pigment (Result () -> next)
  | ModifyPigment ID Pigment (Result () -> next)
  | RemovePigment ID (Result () -> next)
  | CheckPigmentExists ID (Result Bool -> next)

instance Functor PigmentsStoreControlF where
  fmap g (LoadPigments next) = LoadPigments (g . next)
  fmap g (LoadPigment pid next) = LoadPigment pid (g . next)
  fmap g (StorePigment pid p next) = StorePigment pid p (g . next)
  fmap g (ModifyPigment pid p next) = ModifyPigment pid p (g . next)
  fmap g (RemovePigment pid next) = RemovePigment pid (g . next)
  fmap g (CheckPigmentExists pid next) = CheckPigmentExists pid (g . next) 

type PigmentsStoreControlL = Free PigmentsStoreControlF

loadPigments :: PigmentsStoreControlL (Result PigmentsMap)
loadPigments = Free (LoadPigments Pure)

loadPigment :: ID -> PigmentsStoreControlL (Result Pigment)
loadPigment pid = Free (LoadPigment pid Pure)

storePigment :: ID -> Pigment -> PigmentsStoreControlL (Result ())
storePigment pid p = Free (StorePigment pid p Pure)

modifyPigment :: ID -> Pigment -> PigmentsStoreControlL (Result ())
modifyPigment pid p = Free (ModifyPigment pid p Pure)

checkPigmentExists :: ID -> PigmentsStoreControlL (Result Bool)
checkPigmentExists pid = Free (CheckPigmentExists pid Pure)
