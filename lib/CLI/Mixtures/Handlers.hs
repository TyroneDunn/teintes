module CLI.Mixtures.Handlers where

import Core.App.Lang (AppM)
import qualified Core.Mixtures.Language.Commands as Cmd
import Core.Mixtures.Language.Utils
import CLI.App.Utils
import CLI.Mixtures.Utils

viewMixtures :: AppM ()
viewMixtures = do
  ms <- Cmd.getMixtures
  putLine "All Mixtures:"
  putMapView ms

viewMixture :: AppM ()
viewMixture = do
  putLine "Display Mixture"
  id <- queryID
  mixtureRecord <- Cmd.getMixture id
  putMixtureRecordView mixtureRecord

addMixture :: AppM ()
addMixture = do
  putLine "New Mixture"
  id <- queryID
  ensureMixtureDoesNotExist id
  mixture <- queryMixtureDefinition
  Cmd.addMixture id mixture
  putLine ("Mixture " ++ id ++ " added.")

modifyMixture :: AppM ()
modifyMixture = do
  putLine "Modify Mixture"
  id <- queryID
  ensureMixtureExists id
  mixture <- queryMixtureDefinition
  Cmd.modifyMixture id mixture
  putLine ("Mixture " ++ id ++ " modified.")
  
removeMixture :: AppM ()
removeMixture = do
  putLine "Remove Mixture"
  id <- queryID
  ensureMixtureExists id
  Cmd.removeMixture id
  putLine ("Mixture " ++ id ++ " removed.")
