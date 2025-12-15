module Teintes.InternalDSLV2.Impure.QueryLanguage where

import Teintes.CoreV2.App    ( ID )
import Teintes.CoreV2.Impure ( ImpureTone, Component )
import Control.Monad.Free    ( Free(..) )

-- Impure Tone Query Language
type ImpureToneQL = Free ImpureToneQF

data ImpureToneQF next
  = InsertComponent Component ID (() -> next)
  | RemoveComponent ID ID (() -> next)
  | RemoveImpureTone ID (() -> next)
  | ShowImpureTone ID (() -> next)
  | ShowImpureTones (() -> next)
  | StoreImpureTone ImpureTone (() -> next)

instance Functor ImpureToneQF where
  fmap g (InsertComponent c iid next)   = InsertComponent c iid (g . next)
  fmap g (RemoveComponent cid iid next) = RemoveComponent cid iid (g . next)
  fmap g (RemoveImpureTone iid next)    = RemoveImpureTone iid (g . next)
  fmap g (ShowImpureTone iid next)      = ShowImpureTone iid (g . next)
  fmap g (ShowImpureTones next)         = ShowImpureTones (g . next)
  fmap g (StoreImpureTone i next)       = StoreImpureTone i (g . next)

insertComponent :: ID -> ImpureToneQL ()
insertComponent c iid = Free (InsertComponent c iid Pure)

removeComponent :: ID -> ImpureToneQL ()
removeComponent cid iid = Free (RemoveComponent cid iid Pure)

removeImpureTone :: ID -> ImpureToneQL ()
removeImpureTone iid = Free (RemoveImpureTone iid Pure)

showImpureTone :: ID -> ImpureToneQL ()
showImpureTone iid = Free (ShowImpureTone iid Pure)

showImpureTones :: ImpureToneQL ()
showImpureTones = Free (ShowImpureTones Pure)

storeImpureTone :: ID -> ImpureTone -> ImpureToneQL ()
storeImpureTone iid m = Free (StoreImpureTone iid m Pure)
