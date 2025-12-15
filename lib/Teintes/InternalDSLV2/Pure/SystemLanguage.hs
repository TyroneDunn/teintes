module Teintes.InternalDSLV2.Pure.SystemLanguage where

import Teintes.CoreV2.App  ( Error, ID, Result )
import Teintes.CoreV2.Pure ( PureTone )
import Control.Monad.Free  ( Free(..) )

-- Pure Tone System Language
type PureToneSL = Free PureToneSF

data PureToneSF next
  = LoadPureTones              (Result [PureTone] -> next)
  | LoadPureTone   ID          (Result PureTone -> next)
  | StorePureTone  PureTone    (Result () -> next)
  | ModifyPureTone ID PureTone (Result () -> next)
  | RemovePureTone ID          (Result () -> next)
  | ShowPureTone   ID PureTone (() -> next)
  | ShowPureTones  [PureTone]  (() -> next)
  | PureToneExists ID          (Result Bool -> next)

instance Functor PureToneSF where
  fmap g (LoadPureTones        next) = LoadPureTones        (g . next)
  fmap g (LoadPureTone   pid   next) = LoadPureTone   pid   (g . next)
  fmap g (StorePureTone  pid p next) = StorePureTone  pid p (g . next)
  fmap g (ModifyPureTone pid p next) = ModifyPureTone pid p (g . next)
  fmap g (RemovePureTone pid   next) = RemovePureTone pid   (g . next)
  fmap g (ShowPureTone   pid p next) = ShowPureTone   pid p (g . next)
  fmap g (ShowPureTones  ps    next) = ShowPureTones  ps    (g . next)
  fmap g (PureToneExists pid   next) = PureToneExists pid   (g . next)

loadPureTones :: PureToneSL (Result [PureTone])
loadPureTones = Free (LoadPureTones Pure)

loadPureTone :: ID -> PureToneSL (Result PureTone)
loadPureTone pid = Free (LoadPureTone pid Pure)

storePureTone :: ID -> PureTone -> PureToneSL (Result ())
storePureTone pid p = Free (StorePureTone pid p Pure)

modifyPureTone :: ID -> PureTone -> PureToneSL (Result ())
modifyPureTone pid p = Free (ModifyPureTone pid p Pure)

removePureTone :: ID -> PureToneSL (Result ())
removePureTone pid = Free (RemovePureTone pid Pure)

showPureTone :: ID -> PureTone -> PureToneSL ()
showPureTone pid p = Free (ShowPureTone pid p Pure)

showPureTones :: PureTonesMap -> PureToneSL ()
showPureTones ps = Free (ShowPureTones ps Pure)

pureToneExists :: ID -> PureToneSL (Result Bool)
pureToneExists pid = Free (PureToneExists pid Pure)
