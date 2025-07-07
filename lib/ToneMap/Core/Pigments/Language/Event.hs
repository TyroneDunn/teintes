module ToneMap.Core.Pigments.Language.Event where

import ToneMap.Core.App.Domain ( Error, ID )
import ToneMap.Core.Pigments.Domain ( Pigment )
import Control.Monad.Free ( Free(..) )

{- TODO
Rename Get to Load
-}
data PigmentsStoreEventF next
  = LoadPigmentsRequest (() -> next)
  | LoadPigmentRequest ID (() -> next)
  | StorePigmentRequest ID Pigment (() -> next)
  | PigmentStored ID Pigment (() -> next)
  | StorePigmentFailure ID Pigment Error (() -> next)

instance Functor PigmentsStoreEventF where
  fmap g (LoadPigmentsRequest next) = LoadPigmentsRequest (g . next)
  fmap g (LoadPigmentRequest pid next) = LoadPigmentRequest pid (g . next)
  fmap g (StorePigmentRequest pid p next) = StorePigmentRequest pid p (g . next)
  fmap g (PigmentStored pid p next) = PigmentStored pid p (g . next)
  fmap g (StorePigmentFailure pid p err next) = StorePigmentFailure pid p err (g . next)

type PigmentsStoreEventL a = Free PigmentsStoreEventF a

requestLoadPigments :: PigmentsStoreEventL ()
requestLoadPigments = Free (LoadPigmentsRequest Pure)

requestLoadPigment :: ID -> PigmentsStoreEventL ()
requestLoadPigment pid = Free (LoadPigmentRequest pid Pure)

requestStorePigment :: ID -> Pigment -> PigmentsStoreEventL ()
requestStorePigment pid p = Free (StorePigmentRequest pid p Pure)
