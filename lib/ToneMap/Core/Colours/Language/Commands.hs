module Core.Colours.Language.Commands where

import Core.App.Lang (AppM)
import Core.Colours.Domain (Colour, ColoursMap)
import Core.Colours.Language.Utils
  ( getColoursFromStore
  , getColourFromStore
  , addColourToStore
  , modifyColourInStore
  , removeColourFromStore
  , ensureColourExists
  , ensureColourDoesNotExist
  )
import Common.ID (ID)

getColours :: AppM ColoursMap
getColours = getColoursFromStore

getColour :: ID -> AppM (ID,Colour)
getColour id = getColourFromStore id

addColour :: ID -> Colour -> AppM ()
addColour id colour = do
  ensureColourDoesNotExist id
  addColourToStore id colour

modifyColour :: ID -> Colour -> AppM ()
modifyColour id colour = do
  ensureColourExists id
  modifyColourInStore id colour

removeColour :: ID -> AppM ()
removeColour id = do
  ensureColourExists id
  removeColourFromStore id
