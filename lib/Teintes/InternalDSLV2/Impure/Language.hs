module Teintes.InternalDSLV2.Impure.Language
    ( ImpureToneL
    , ImpureToneF(..)
    , assertImpureToneExists
    , printImpureTone
    , printImpureTones
    , readImpureTone
    , readImpureTones
    , removeImpureTone
    , storeImpureTone
    , takeImpureTone
    ) where

import Control.Monad.Free ( Free(..) )
import Teintes.CoreV2.App ( ID, Result )
import Teintes.CoreV2.Impure ( ImpureTone, Component )
import Teintes.CoreV2.Impure.Map ( ImpureTonesMap )


type ImpureToneL = Free ImpureToneF

data ImpureToneF next
    = AssertImpureToneExists ID       (Result () -> next)
    | InsertComponent  Component ID   (Result () -> next)
    | PrintImpureTone  ImpureTone     (() -> next)
    | PrintImpureTones ImpureTonesMap (() -> next)
    | ReadImpureTone   ID             (Result ImpureTone -> next)
    | ReadImpureTones                 (Result ImpureTonesMap -> next)
    | RemoveImpureTone String         (Result () -> next)
 --   replace store with put
    | StoreImpureTone  ImpureTone     (Result () -> next)
    | TakeImpureTone   ID             (Result ImpureTone -> next)
 -- | TakeImpureTone ...
 -- | RemoveComponent  ID ID (Result () -> next)
 -- | ImpureToneIsDependee ID (Result Bool -> next)
 -- | PureToneIsDependee ID (Result Bool -> next)

instance Functor ImpureToneF where
    fmap g (AssertImpureToneExists iid next) = AssertImpureToneExists     iid     (g . next)
    fmap g (InsertComponent c iid next)    = InsertComponent      c iid   (g . next)
    fmap g (PrintImpureTone i next)        = PrintImpureTone      i       (g . next)
    fmap g (PrintImpureTones is next)      = PrintImpureTones     is      (g . next)
    fmap g (ReadImpureTone iid next)       = ReadImpureTone       iid     (g . next)
    fmap g (ReadImpureTones next)          = ReadImpureTones              (g . next)
    fmap g (RemoveImpureTone iid next)     = RemoveImpureTone     iid     (g . next)
    fmap g (StoreImpureTone i next)        = StoreImpureTone      i       (g . next)
    fmap g (TakeImpureTone iid next)       = ReadImpureTone       iid     (g . next)
 -- fmap g (RemoveComponent cid iid next)  = RemoveComponent      cid iid (g . next)
 -- fmap g (ImpureToneIsDependee iid next) = ImpureToneIsDependee iid  (g . next)
 -- fmap g (PureToneIsDependee pid next)   = PureToneIsDependee   pid     (g . next)

  
assertImpureToneExists :: ID -> ImpureToneL (Result ())
assertImpureToneExists iid = Free (AssertImpureToneExists iid Pure)

printImpureTone :: ImpureTone -> ImpureToneL ()
printImpureTone i = Free (PrintImpureTone i Pure)

printImpureTones :: ImpureTonesMap -> ImpureToneL ()
printImpureTones is = Free (PrintImpureTones is Pure)

readImpureTone :: ID -> ImpureToneL (Result ImpureTone)
readImpureTone iid = Free (ReadImpureTone iid Pure)

readImpureTones :: ImpureToneL (Result ImpureTonesMap)
readImpureTones = Free (ReadImpureTones Pure)

removeImpureTone :: String -> ImpureToneL (Result ())
removeImpureTone iid = Free (RemoveImpureTone iid Pure)

storeImpureTone :: ImpureTone -> ImpureToneL (Result ())
storeImpureTone i = Free (StoreImpureTone i Pure)

takeImpureTone :: ID -> ImpureToneL (Result ImpureTone)
takeImpureTone iid = Free (TakeImpureTone iid Pure)

{-
removeComponent :: ID -> ID -> ImpureToneL (Result ())
removeComponent cid iid = Free (RemoveComponent cid iid Pure) 
-}
