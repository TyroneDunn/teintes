module Teintes.CoreV2.Pure.Map
    ( PureTonesMap
    , deletePureTone
    , insertPureTone
    , lookupPureTone
    , pureToneExists
    , updatePureTone
    ) where

import Data.Map ( Map )
import Teintes.CoreV2.App.Error ( Error(..) )
import Teintes.CoreV2.App.ID ( ID )
import Teintes.CoreV2.App.Result ( Result )
import Teintes.CoreV2.Pure.Domain ( PureTone(..) )

import qualified Data.Map as M

type PureTonesMap = Map ID PureTone

deletePureTone :: ID -> PureTonesMap -> Result PureTonesMap
deletePureTone pid ps =
    if pureToneExists pid ps
    then Right (M.delete pid ps)
    else Left (ResourceNotFound ("Tone '" ++ pid ++ "' not found"))

insertPureTone :: PureTone -> PureTonesMap -> Result PureTonesMap
insertPureTone p@(PureTone name _ _ _) ps =
    if pureToneExists name ps
    then Left (ResourceAlreadyExists ("Tone '" ++ name ++ "' already exists"))
    else Right (M.insert name p ps)

lookupPureTone :: ID -> PureTonesMap -> Result PureTone
lookupPureTone pid ps =
    case M.lookup pid ps of
    Nothing -> Left (ResourceNotFound ("PureTone '" ++ pid ++ "' not found"))
    Just p  -> Right p 

pureToneExists :: ID -> PureTonesMap -> Bool
pureToneExists pid ps =
    case M.lookup pid ps of
    Nothing -> False
    Just _  -> True

updatePureTone :: ID -> PureTone -> PureTonesMap -> Result PureTonesMap
updatePureTone pid p' ps =
    if pureToneExists pid ps
    then Right (M.update (const (Just p')) pid ps)
    else Left (ResourceNotFound ("Tone '" ++ pid ++ "' not found"))
