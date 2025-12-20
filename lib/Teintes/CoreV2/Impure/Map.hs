module Teintes.CoreV2.Impure.Map
    ( ImpureTonesMap
    , lookupImpureTone
    , insertImpureTone
    , updateImpureTone
    , deleteImpureTone
    ) where

import Data.Map ( Map )
import Teintes.CoreV2.App ( ID, Result, success, failure )
import Teintes.CoreV2.Impure.Domain ( ImpureTone(..), Components )
import Teintes.CoreV2.Impure.Error ( impureToneNotFound, impureToneAlreadyExists )

import qualified Data.Map as Map


type ImpureTonesMap = Map ID Components

lookupImpureTone :: ID -> ImpureTonesMap -> Result ImpureTone
lookupImpureTone iid cs =
    case Map.lookup iid cs of
      Nothing -> failure (impureToneNotFound iid)
      Just cs -> success (ImpureTone iid cs) 

insertImpureTone :: ImpureTone -> ImpureTonesMap -> Result ImpureTonesMap
insertImpureTone (ImpureTone iid cs) is =
    case Map.lookup iid is of
      Just _  -> failure (impureToneAlreadyExists iid)
      Nothing -> success (Map.insert iid cs is)

updateImpureTone :: ID -> Components -> ImpureTonesMap -> Result ImpureTonesMap
updateImpureTone iid cs is =
    case Map.lookup iid is of
      Nothing -> failure (impureToneNotFound iid)
      Just _  -> success (Map.update (const (Just cs)) iid is)

deleteImpureTone :: ID -> ImpureTonesMap -> Result ImpureTonesMap
deleteImpureTone iid is =
    case Map.lookup iid is of
      Nothing -> failure (impureToneNotFound iid)
      Just _  -> success (Map.delete iid is)
