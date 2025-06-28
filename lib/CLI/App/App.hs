module CLI.App.App
  (app) where

import CLI.App.Utils
import Core.App.Lang (AppM)
import qualified CLI.Colours.App as Colours
import qualified CLI.Mixtures.App as Mixtures
import qualified CLI.Pigments.App as Pigments

options =
  [ "(1): Colours"
  , "(2): Mixtures"
  , "(3): Pigments"
  , "(0): Exit (or Ctrl-C)"
  ]

app :: AppM ()
app = do
  putProjectName
  putOptions options
  selectedOption <- getOption
  route selectedOption
      
route "1" = do
  Colours.app
  app
route "2" = do
  Mixtures.app
  app
route "3" = do
  Pigments.app
  app
route "0" = exit
route ""  = app
route  _  = do
  putError "Unspecified option."
  app
