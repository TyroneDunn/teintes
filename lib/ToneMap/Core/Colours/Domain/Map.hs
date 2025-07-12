module ToneMap.Core.Colours.Domain.Map where

import ToneMap.Core.Colours.Domain.Colour ( Colour )
import ToneMap.Core.Colours.Domain.Error
  ( colourNotFound, colourAlreadyExists )
import ToneMap.Core.App.Domain
  ( ID
  , Result
  , success
  , failure )
import Data.Map ( Map )
import qualified Data.Map as M
  ( lookup
  , insert
  , update
  , delete )

type ColoursMap = Map ID Colour

lookupColour :: ID -> ColoursMap -> Result Colour
lookupColour id cs =
  case M.lookup id cs of
    Nothing -> failure (colourNotFound id)
    Just c  -> success c 

insertColour :: ID -> Colour -> ColoursMap -> Result ColoursMap
insertColour id c cs =
  case M.lookup id cs of
    Just _  -> failure (colourAlreadyExists id)
    Nothing -> success ( M.insert id c cs)

updateColour :: ID -> Colour -> ColoursMap -> Result ColoursMap
updateColour id c' cs =
  case M.lookup id cs of
    Nothing -> failure (colourNotFound id)
    Just c  -> success (M.update (const (Just c')) id cs)

deleteColour :: ID -> ColoursMap -> Result ColoursMap
deleteColour id cs =
  case M.lookup id cs of
    Nothing -> failure (colourNotFound id)
    Just c  -> success (M.delete id cs) 
