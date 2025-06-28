module Core.Mixtures.Domain.Map where

import Core.Mixtures.Domain.Mixture (Mixture)
import Core.Mixtures.Domain.Error
  ( mixtureNotFound
  , mixtureAlreadyExists )
import Common.ID (ID)
import Common.Result
  ( Result
  , success
  , failure
  )
import qualified Data.Map as M

type MixtureMap = M.Map ID Mixture

lookupMixture :: ID -> MixtureMap -> Result Mixture
lookupMixture id ms =
  case M.lookup id ms of
    Nothing -> failure (mixtureNotFound id)
    Just m  -> success m 

insertMixture :: ID -> Mixture -> MixtureMap -> Result MixtureMap
insertMixture id m ms =
  case M.lookup id ms of
    Just _  -> failure (mixtureAlreadyExists id)
    Nothing -> success (M.insert id m ms)

updateMixture :: ID -> Mixture -> MixtureMap -> Result MixtureMap
updateMixture id m' ms =
  case M.lookup id ms of
    Nothing -> failure (mixtureNotFound id)
    Just m  -> success (M.update (const (Just m')) id ms)

deleteMixture :: ID -> MixtureMap -> Result MixtureMap
deleteMixture id ms =
  case M.lookup id ms of
    Nothing -> failure (mixtureNotFound id)
    Just m  -> success (M.delete id ms) 
