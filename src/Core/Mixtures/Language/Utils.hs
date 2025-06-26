module Core.Mixtures.Language.Utils where

import Core.App.Lang
import Core.App.Env
import Core.Mixtures.Domain
  ( Mixture(..)
  , MixtureUnit(..)
  , MixtureUnitType(..)
  , MixturesStore(..)
  , MixtureMap
  , mixtureNotFound
  , mixtureAlreadyExists
  )
import Core.Pigments.Language.Utils (ensurePigmentExists)
import Core.Pigments.Domain (pigmentNotFound)
import Common.ID (ID)

mixturesStore :: AppM MixturesStore
mixturesStore = do
  Env _ _ mixturesStore _ <- ask
  return mixturesStore

getMixturesFromStore :: AppM MixtureMap
getMixturesFromStore = do
  store <- mixturesStore
  liftSafeIO (msGetMixtures store)

getMixtureFromStore :: ID -> AppM (ID, Mixture)
getMixtureFromStore id = do
  store <- mixturesStore
  liftSafeIO (msGetMixture store id)

addMixtureToStore :: ID -> Mixture -> AppM ()
addMixtureToStore id mixture = do
  store <- mixturesStore
  liftSafeIO (msAddMixture store id mixture)

modifyMixtureInStore :: ID -> Mixture -> AppM ()
modifyMixtureInStore id mixture = do
  store <- mixturesStore
  liftSafeIO (msModifyMixture store id mixture)

removeMixtureFromStore :: ID -> AppM ()
removeMixtureFromStore id = do
  store <- mixturesStore
  liftSafeIO (msRemoveMixture store id)

mixtureExistsInStore :: ID -> AppM Bool
mixtureExistsInStore id = do
  store <- mixturesStore
  liftSafeIO (msMixtureExists store id)

ensureMixtureExists :: ID -> AppM ()
ensureMixtureExists id = do
  store <- mixturesStore
  mixtureExists <- liftSafeIO (msMixtureExists store id)
  if not mixtureExists
    then throwError (mixtureNotFound id)
    else return ()

ensureMixtureDoesNotExist :: ID -> AppM ()
ensureMixtureDoesNotExist id = do
  store <- mixturesStore
  mixtureExists <- liftSafeIO (msMixtureExists store id)
  if mixtureExists
    then throwError (mixtureAlreadyExists id)
    else return ()

ensureMixtureUnitExists :: ID -> (ID -> MixtureUnitType) -> AppM ()
ensureMixtureUnitExists id f = do
  case (f id) of
    (MUPigment _) -> ensurePigmentExists id
    (MUMixture _) -> ensureMixtureExists id
