module Teintes.InternalDSLV2.Pure.QueryLanguage where

import Teintes.CoreV2.App  ( ID )
import Teintes.CoreV2.Pure ( PureTone )
import Control.Monad.Free  ( Free(..) )

-- Pure Tone Query Language
type PureToneQL = Free PureToneQF

data PureToneQF next
  = ModifyPureTone ID PureTone (() -> next)
  | RemovePureTone ID          (() -> next)
  | ShowPureTones              (() -> next)
  | ShowPureTone   ID          (() -> next)
  | StorePureTone  ID PureTone (() -> next)

instance Functor PureToneQF where
  fmap g (ModifyPureTone pid p next) = ModifyPureTone pid p (g . next)
  fmap g (RemovePureTone pid   next) = RemovePureTone pid   (g . next)
  fmap g (ShowPureTones        next) = ShowPureTones        (g . next)
  fmap g (ShowPureTone   pid   next) = ShowPureTone   pid   (g . next)
  fmap g (StorePureTone  p     next) = StorePureTone  p     (g . next)

modifyPureTone :: ID -> PureTone -> PureToneQL ()
modifyPureTone pid p = Free (ModifyPureTone pid p Pure)

removePureTone :: ID -> PureToneQL ()
removePureTone pid = Free (RemovePureTone pid Pure)

showPureTones :: PureToneQL ()
showPureTones = Free (ShowPureTones Pure)

showPureTone :: ID -> PureToneQL ()
showPureTone pid = Free (ShowPureTone pid Pure)

storePureTone :: ID -> PureTone -> PureToneQL ()
storePureTone pid p = Free (StorePureTone pid p Pure)
