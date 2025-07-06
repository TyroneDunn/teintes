module ToneMap.Core.Pigments.Language.Event where

import ToneMap.Core.App.Domain ( ID )
import ToneMap.Core.Pigments.Domain ( Pigment )
import Control.Monad.Free ( Free(..) )

{- TODO
Define Pigments Store Control Free eDSL
Improve event naming
-}
data PigmentsStoreControlF next
  = GetPigmentsRequested (() -> next)
  | GetPigmentRequested ID (() -> next)
  | AddPigmentRequested ID Pigment (() -> next)
  | PigmentAdded ID Pigment (() -> next)
  | StorePigmentFailure ID Pigment Error (() -> next)

instance Functor PigmentsStoreControlF where
  fmap g (GetPigmentsRequested next) = GetPigmentsRequested (g . next)
  fmap g (GetPigmentRequested pid next) = GetPigmentRequested pid (g . next)
  fmap g (AddPigmentRequested pid p next) = AddPigmentRequested pid p (g . next)
  fmap g (PigmentAdded pid p next) = PigmentAdded pid p (g . next)
  fmap g (StorePigmentFailure pid p err next) = StorePigmentFailure pid p err (g . next)

type PigmentsStoreControlL a = Free PigmentsStoreControlF a

type Error = String
