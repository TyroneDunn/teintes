module CLI.Colours.Handlers where

import Core.App.Lang (AppM)
import CLI.App.Utils
import CLI.Colours.Utils
import qualified Core.Colours.Language.Commands as Cmd
import Core.Colours.Language.Utils

viewColours :: AppM ()
viewColours = do
  cs <- Cmd.getColours
  putLine "All Colours:" 
  putMapView cs

viewColour :: AppM ()
viewColour = do
  putLine "Display Colour"
  id <- queryID
  colourRecord <- Cmd.getColour id
  putColourRecordView colourRecord

addColour :: AppM ()
addColour = do
  putLine "New Colour"
  id <- queryID
  ensureColourDoesNotExist id
  colour <- queryColourDefinition
  Cmd.addColour id colour
  putLine ("Colour " ++ id ++ " added.")

modifyColour :: AppM ()
modifyColour = do
  putLine "Modify Colour"
  id <- queryID
  ensureColourExists id
  colour <- queryColourDefinition
  Cmd.modifyColour id colour
  putLine ("Colour " ++ id ++ " modified.")

removeColour :: AppM ()
removeColour = do
  putLine "Remove Colour"
  id <- queryID
  ensureColourExists id
  Cmd.removeColour id
  putLine ("Colour " ++ id ++ " removed.")
