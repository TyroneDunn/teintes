module Teintes.Core.Pigments.Language.Effect where

import Teintes.Core.App.Domain ( Error, ID, Result, StoreSchema )
import Teintes.Core.Pigments.Domain ( Pigment, PigmentsMap )
import Control.Monad.Free ( Free(..) )
import Data.Either.Validation

type PigmentsStoreInitialisationL = Free PigmentsStoreInitialisationF

data PigmentsStoreInitialisationF next
  = InitialisePigmentsStore StoreSchema (() -> next)

instance Functor PigmentsStoreInitialisationF where
  fmap g (InitialisePigmentsStore schema next)
    = InitialisePigmentsStore schema (g . next) 

initPigmentsStore :: StoreSchema -> PigmentsStoreInitialisationL ()
initPigmentsStore schema = Free (InitialisePigmentsStore schema Pure)


type PigmentsStoreControlL = Free PigmentsStoreControlF

data PigmentsStoreControlF next
  = LoadPigments (Result PigmentsMap -> next)
  | LoadPigment ID (Result Pigment -> next)
  | StorePigment ID Pigment (Result () -> next)
  | ModifyPigment ID Pigment (Result () -> next)
  | RemovePigment ID (Result () -> next)
  | ShowPigment ID Pigment (() -> next)
  | ShowPigments PigmentsMap (() -> next)
  | CheckPigmentExists ID (Validation [Error] Bool -> next)

instance Functor PigmentsStoreControlF where
  fmap g (LoadPigments next) = LoadPigments (g . next)
  fmap g (LoadPigment pid next) = LoadPigment pid (g . next)
  fmap g (StorePigment pid p next) = StorePigment pid p (g . next)
  fmap g (ModifyPigment pid p next) = ModifyPigment pid p (g . next)
  fmap g (RemovePigment pid next) = RemovePigment pid (g . next)
  fmap g (ShowPigment pid p next) = ShowPigment pid p (g . next)
  fmap g (ShowPigments ps next) = ShowPigments ps (g . next)
  fmap g (CheckPigmentExists pid next) = CheckPigmentExists pid (g . next)

loadPigments :: PigmentsStoreControlL (Result PigmentsMap)
loadPigments = Free (LoadPigments Pure)

loadPigment :: ID -> PigmentsStoreControlL (Result Pigment)
loadPigment pid = Free (LoadPigment pid Pure)

storePigment :: ID -> Pigment -> PigmentsStoreControlL (Result ())
storePigment pid p = Free (StorePigment pid p Pure)

modifyPigment :: ID -> Pigment -> PigmentsStoreControlL (Result ())
modifyPigment pid p = Free (ModifyPigment pid p Pure)

removePigment :: ID -> PigmentsStoreControlL (Result ())
removePigment pid = Free (RemovePigment pid Pure)

showPigment :: ID -> Pigment -> PigmentsStoreControlL ()
showPigment pid p = Free (ShowPigment pid p Pure)

showPigments :: PigmentsMap -> PigmentsStoreControlL ()
showPigments ps = Free (ShowPigments ps Pure)

checkPigmentExists :: ID -> PigmentsStoreControlL (Validation [Error] Bool)
checkPigmentExists pid = Free (CheckPigmentExists pid Pure)
