module Teintes.InternalDSLV2.Impure.SystemLanguage where

import Teintes.CoreV2.App    ( ID, Result )
import Teintes.CoreV2.Impure ( ImpureTone, Component )
import Control.Monad.Free    ( Free(..) )

-- Impure Tone System Language
type ImpureToneSL = Free ImpureToneSF

data ImpureToneSF next
  = ImpureToneExists ID (Result Bool -> next)
  | ImpureToneIsDependee ID (Result Bool -> next)
  | LoadImpureTone ID (Result ImpureTone -> next)
  | LoadImpureTones (Result [ImpureTone] -> next)
  | RemoveImpureTone ID (Result () -> next)
  | ShowImpureTone ID ImpureTone (() -> next)
  | ShowImpureTones [ImpureTone]  (() -> next)
  | StoreImpureTone ID ImpureTone (Result () -> next)
  | InsertComponent Component ID (Result () -> next)
  | RemoveComponent ID ID (Result () -> next)
  | PureToneIsDependee ID (Result Bool -> next)
    -- TODO - Move to more appropriate module, perhaps Pure.SystemLanguage

instance Functor ImpureToneSF where
  fmap g (ImpureToneExists iid next)     = ImpureToneExists     iid     (g . next)
  fmap g (ImpureToneIsDependee iid next) = ImpureToneIsDependee iid     (g . next)
  fmap g (LoadImpureTone iid next)       = LoadImpureTone       iid     (g . next)
  fmap g (LoadImpureTones next)          = LoadImpureTones              (g . next)
  fmap g (RemoveImpureTone iid next)     = RemoveImpureTone     iid     (g . next)
  fmap g (ShowImpureTone iid m next)     = ShowImpureTone       iid m   (g . next)
  fmap g (ShowImpureTones is next)       = ShowImpureTones      is      (g . next)
  fmap g (StoreImpureTone iid m next)    = StoreImpureTone      iid m   (g . next)
  fmap g (InsertComponent c iid next)    = InsertComponent      c iid   (g . next)
  fmap g (RemoveComponent cid iid next)  = RemoveComponent      cid iid (g . next)
  fmap g (PureToneIsDependee pid next)   = PureToneIsDependee   pid     (g . next)

impureToneExists :: ID -> ImpureToneSL (Result Bool)
impureToneExists iid = Free (ImpureToneExists iid Pure)

impureToneIsDependee :: ID -> ImpureToneSL (Result Bool)
impureToneIsDependee iid = Free (ImpureToneIsDependee iid Pure)

loadImpureTone :: ID -> ImpureToneSL (Result ImpureTone)
loadImpureTone iid = Free (LoadImpureTone iid Pure)

loadImpureTones :: ImpureToneSL (Result [ImpureTone])
loadImpureTones = Free (LoadImpureTones Pure)

storeImpureTone :: ID -> ImpureTone -> ImpureToneSL (Result ())
storeImpureTone iid m = Free (StoreImpureTone iid m Pure)

removeImpureTone :: ID -> ImpureToneSL (Result ())
removeImpureTone iid = Free (RemoveImpureTone iid Pure)

showImpureTone :: ID -> ImpureTone -> ImpureToneSL ()
showImpureTone iid m = Free (ShowImpureTone iid m Pure)

showImpureTones :: ImpureTonesMap -> ImpureToneSL ()
showImpureTones ms = Free (ShowImpureTones ms Pure)

insertComponent :: Component -> ID -> ImpureToneSL (Result ())
insertComponent c iid = Free (InsertComponent c iid Pure) 

removeComponent :: ID -> ID -> ImpureToneSL (Result ())
removeComponent cid iid = Free (RemoveComponent cid iid Pure) 

pureToneIsDependee :: ID -> ImpureToneSL (Result Bool)
pureToneIsDependee pid = Free (PureToneIsDependee pid Pure)
