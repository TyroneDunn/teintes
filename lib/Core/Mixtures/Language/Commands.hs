module Core.Mixtures.Language.Commands where

import Core.App.Lang (AppM)
import Core.Mixtures.Domain (Mixture, MixtureMap)
import Core.Mixtures.Language.Utils
import Common.ID (ID)

getMixtures :: AppM MixtureMap
getMixtures = getMixturesFromStore

getMixture :: ID -> AppM (ID, Mixture)
getMixture id = getMixtureFromStore id

addMixture :: ID -> Mixture -> AppM ()
addMixture id mixture = do
  ensureMixtureDoesNotExist id
  addMixtureToStore id mixture

modifyMixture :: ID -> Mixture -> AppM ()
modifyMixture id mixture = do
  ensureMixtureExists id
  modifyMixtureInStore id mixture
  
removeMixture :: ID -> AppM ()
removeMixture id = do
  ensureMixtureExists id
  removeMixtureFromStore id

mixtureExists :: ID -> AppM Bool
mixtureExists id = mixtureExistsInStore id
