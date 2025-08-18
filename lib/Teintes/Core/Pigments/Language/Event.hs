{-# LANGUAGE GADTs #-}
module Teintes.Core.Pigments.Language.Event where

import Teintes.Core.App.Domain
import Teintes.Core.Pigments.Domain
import Control.Monad.Free ( Free(..) )

type PigmentsStoreL = Free PigmentsStoreF

data PigmentsStoreF next
  = forall a. ParsePigmentsStoreApi (PigmentsStoreApiL a) (a -> next)

instance Functor PigmentsStoreF where
  fmap g (ParsePigmentsStoreApi script next) = ParsePigmentsStoreApi script (g . next)

parsePigmentsStoreApi :: PigmentsStoreApiL a -> PigmentsStoreL a
parsePigmentsStoreApi script = Free (ParsePigmentsStoreApi script Pure)


type PigmentsStoreApiL = Free PigmentsStoreApiF

data PigmentsStoreApiF next
  = ShowPigmentsRequest (() -> next)
  | ShowPigmentRequest ID (() -> next)
  | StorePigmentRequest ID Pigment (() -> next)
  | ModifyPigmentRequest ID Pigment (() -> next)
  | RemovePigmentRequest ID (() -> next)

instance Functor PigmentsStoreApiF where
  fmap g (ShowPigmentsRequest next) = ShowPigmentsRequest (g . next)
  fmap g (ShowPigmentRequest pid next) = ShowPigmentRequest pid (g . next)
  fmap g (StorePigmentRequest pid p next) = StorePigmentRequest pid p (g . next)
  fmap g (ModifyPigmentRequest pid p next) = ModifyPigmentRequest pid p (g . next)
  fmap g (RemovePigmentRequest pid next) = RemovePigmentRequest pid (g . next)

requestShowPigments :: PigmentsStoreApiL ()
requestShowPigments = Free (ShowPigmentsRequest Pure)

requestShowPigment :: ID -> PigmentsStoreApiL ()
requestShowPigment pid = Free (ShowPigmentRequest pid Pure)

requestStorePigment :: ID -> Pigment -> PigmentsStoreApiL ()
requestStorePigment pid p = Free (StorePigmentRequest pid p Pure)

requestModifyPigment :: ID -> Pigment -> PigmentsStoreApiL ()
requestModifyPigment pid p = Free (ModifyPigmentRequest pid p Pure)

requestRemovePigment :: ID -> PigmentsStoreApiL ()
requestRemovePigment pid = Free (RemovePigmentRequest pid Pure)
