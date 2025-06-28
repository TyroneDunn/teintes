module CLI.Colours.App
  (app) where

import Core.App.Lang (AppM, catchError)
import CLI.App.Utils
import CLI.Colours.Handlers

options =
  [ "(1): Display Colours"
  , "(2): Display Colour"
  , "(3): Add Colour"
  , "(4): Modify Colour"
  , "(5): Remove Colour"
  , "(0): Back"
  ]

app :: AppM ()
app = do
  putLine "Colours"
  putOptions options
  selectedOption <- getOption
  route selectedOption

route "1" = do
  viewColours  `catchError` handleError 
  app
route "2" = do
  viewColour   `catchError` handleError 
  app
route "3" = do
  addColour    `catchError` handleError 
  app
route "4" = do
  modifyColour `catchError` handleError 
  app
route "5" = do
  removeColour `catchError` handleError 
  app
route "0" = exit
route ""  = app
route  _  = do
  putError "Undefined option"
  app
