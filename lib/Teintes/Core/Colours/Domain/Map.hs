module Teintes.Core.Colours.Domain.Map where

import Teintes.Core.Colours.Domain.Colour ( Colour )
import Teintes.Core.Colours.Domain.Error ( colourNotFound, colourAlreadyExists )
import Teintes.Core.App.Domain ( ID, Result, success, failure )
import Data.Map ( Map )
import qualified Data.Map as M ( lookup, insert, update, delete )

type ColoursMap = Map ID Colour

lookupColour :: ID -> ColoursMap -> Result Colour
lookupColour cid cs
  = case M.lookup cid cs of
      Just c  -> success c 
      Nothing -> failure (colourNotFound cid)

insertColour :: ID -> Colour -> ColoursMap -> Result ColoursMap
insertColour cid c cs
  = case M.lookup cid cs of
      Nothing -> success (M.insert cid c cs)
      Just _  -> failure (colourAlreadyExists cid)
    
updateColour :: ID -> Colour -> ColoursMap -> Result ColoursMap
updateColour cid c' cs
  = case M.lookup cid cs of
      Just _  -> success (M.update (const (Just c')) cid cs)
      Nothing -> failure (colourNotFound cid)

deleteColour :: ID -> ColoursMap -> Result ColoursMap
deleteColour cid cs
  = case M.lookup cid cs of
      Just _  -> success (M.delete cid cs) 
      Nothing -> failure (colourNotFound cid)
