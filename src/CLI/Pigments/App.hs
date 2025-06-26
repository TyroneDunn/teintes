module CLI.Pigments.App
  (app) where

import CLI.App.Utils
  ( putLine
  , putError
  , putOptions
  , getOption
  , exit
  , handleError
  )
import CLI.Pigments.Handlers
import Core.App.Lang (AppM, catchError)

options =
  [ "(1): Display Pigments"
  , "(2): Display Pigment"
  , "(3): Add Pigment"
  , "(4): Modify Pigment"
  , "(5): Remove Pigment"
  , "(0): Back"
  ]

app :: AppM ()
app = do
  putLine "Pigments"
  putOptions options
  selectedOption <- getOption
  route selectedOption

route "1" = do
  viewPigments
  app
route "2" = do
  viewPigment `catchError` handleError 
  app
route "3" = do
  addPigment `catchError` handleError 
  app
route "4" = do
  modifyPigment `catchError` handleError 
  app
route "5" = do
  removePigment `catchError` handleError 
  app
route "0" = exit
route _ = do
  putError "Undefined option"
  app
