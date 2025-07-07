module ToneMap.Core.Pigments.Language.Event where

import ToneMap.Core.App.Domain ( Error, ID )
import ToneMap.Core.Pigments.Domain ( Pigment )
import Control.Monad.Free ( Free(..) )

{- TODO
Rename Get to Load
-}
data PigmentsStoreEventF next
  = GetPigmentsRequest (() -> next)
  | GetPigmentRequest ID (() -> next)
  | AddPigmentRequest ID Pigment (() -> next)
  | PigmentAdded ID Pigment (() -> next)
  | StorePigmentFailure ID Pigment Error (() -> next)

instance Functor PigmentsStoreEventF where
  fmap g (GetPigmentsRequest next) = GetPigmentsRequest (g . next)
  fmap g (GetPigmentRequest pid next) = GetPigmentRequest pid (g . next)
  fmap g (AddPigmentRequest pid p next) = AddPigmentRequest pid p (g . next)
  fmap g (PigmentAdded pid p next) = PigmentAdded pid p (g . next)
  fmap g (StorePigmentFailure pid p err next) = StorePigmentFailure pid p err (g . next)

type PigmentsStoreEventL a = Free PigmentsStoreEventF a

requestLoadPigments :: PigmentsStoreEventL ()
requestLoadPigments = Free (GetPigmentsRequest Pure)

requestLoadPigment :: ID -> PigmentsStoreEventL ()
requestLoadPigment pid = Free (GetPigmentRequest pid Pure)

requestStorePigment :: ID -> Pigment -> PigmentsStoreEventL ()
requestStorePigment pid p = Free (AddPigmentRequest pid p Pure)
