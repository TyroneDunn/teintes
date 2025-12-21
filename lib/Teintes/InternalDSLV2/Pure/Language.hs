module Teintes.InternalDSLV2.Pure.Language where

import Control.Monad.Free ( Free(..) )
import Teintes.CoreV2.App ( Error, ID, Result )
import Teintes.CoreV2.Pure ( PureTone )
import Teintes.CoreV2.Pure.Map ( PureTonesMap )


type PureToneL = Free PureToneF

data PureToneF next
  = LoadPureTone   ID           (Result PureTone -> next)
  | LoadPureTones               (Result PureTonesMap -> next)
  | ModifyPureTone ID PureTone  (Result () -> next)
  | PrintPureTone  PureTone     (() -> next)
  | PrintPureTones PureTonesMap (() -> next)
  | PureToneExists ID           (Result Bool -> next)
  | RemovePureTone String       (Result () -> next)
  | StorePureTone  PureTone     (Result () -> next)

instance Functor PureToneF where
  fmap g (LoadPureTone   pid   next) = LoadPureTone   pid   (g . next)
  fmap g (LoadPureTones        next) = LoadPureTones        (g . next)
  fmap g (ModifyPureTone pid p next) = ModifyPureTone pid p (g . next)
  fmap g (PrintPureTone  p     next) = PrintPureTone  p     (g . next)
  fmap g (PrintPureTones ps    next) = PrintPureTones ps    (g . next)
  fmap g (PureToneExists pid   next) = PureToneExists pid   (g . next)
  fmap g (RemovePureTone pid   next) = RemovePureTone pid   (g . next)
  fmap g (StorePureTone  p     next) = StorePureTone  p     (g . next)


loadPureTone :: ID -> PureToneL (Result PureTone)
loadPureTone pid = Free (LoadPureTone pid Pure)

loadPureTones :: PureToneL (Result PureTonesMap)
loadPureTones = Free (LoadPureTones Pure)

modifyPureTone :: ID -> PureTone -> PureToneL (Result ())
modifyPureTone pid p = Free (ModifyPureTone pid p Pure)

printPureTone :: PureTone -> PureToneL ()
printPureTone p = Free (PrintPureTone p Pure)

printPureTones :: PureTonesMap -> PureToneL ()
printPureTones ps = Free (PrintPureTones ps Pure)

pureToneExists :: ID -> PureToneL (Result Bool)
pureToneExists pid = Free (PureToneExists pid Pure)

removePureTone :: String -> PureToneL (Result ())
removePureTone pid = Free (RemovePureTone pid Pure)

storePureTone :: PureTone -> PureToneL (Result ())
storePureTone p = Free (StorePureTone p Pure)
