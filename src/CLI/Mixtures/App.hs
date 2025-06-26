module CLI.Mixtures.App (app) where

import Core.App.Lang (AppM, catchError)
import CLI.App.Utils
  ( putLine
  , putOptions
  , getOption
  , putError
  , handleError
  , exit
  )
import CLI.Mixtures.Handlers

options =
  [ "(1): Display Mixtures"
  , "(2): Display Mixture"
  , "(3): Add Mixture"
  , "(4): Modify Mixture"
  , "(5): Remove Mixture"
  , "(0): Back"
  ]

app :: AppM ()
app = do
  putLine "Mixtures:"
  putOptions options
  selectedOption <- getOption
  route selectedOption

route "1" = do
  viewMixtures `catchError` handleError 
  app
route "2" = do
  viewMixture `catchError` handleError 
  app
route "3" = do
  addMixture `catchError` handleError 
  app
route "4" = do
  modifyMixture `catchError` handleError 
  app
route "5" = do
  removeMixture `catchError` handleError 
  app
route "0" = exit
route ""  = app
route _   = do
  putError "Undefined option."
  app
